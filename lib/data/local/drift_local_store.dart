import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uptimex/core/utils/json_read.dart';
import 'package:uptimex/data/db/app_database.dart';
import 'package:uptimex/data/local/local_store.dart';
import 'package:uptimex/domain/sync/sync_models.dart';

T _enum<T extends Enum>(List<T> values, String name, T fallback) =>
    values.firstWhere((v) => v.name == name, orElse: () => fallback);

/// [LocalStore] on SQLite (drift).
class DriftLocalStore implements LocalStore {
  DriftLocalStore(this._db);

  final AppDatabase _db;

  // ---- Response cache ----

  @override
  Future<CachedBody?> readCache(String key) async {
    final row = await _db.readCache(key);
    return row == null ? null : (body: row.body, storedAt: row.storedAt);
  }

  @override
  Future<void> writeCache(String key, String body, DateTime at) => _db.writeCache(key, body, at);

  @override
  Future<void> clearCache() => _db.clearCache();

  // ---- Mutation queue ----

  OutboxItem _toItem(OutboxRow r) => OutboxItem(
    id: r.id,
    seq: r.seq,
    userId: r.userId,
    jobId: r.jobId,
    kind: _enum(MutationKind.values, r.kind, MutationKind.saveReport),
    payload: asMap(_decode(r.payload)) ?? const {},
    localTimestamp: r.localTimestamp,
    status: _enum(MutationStatus.values, r.status, MutationStatus.pending),
    attempts: r.attempts,
    lastAttemptAt: r.lastAttemptAt,
    nextAttemptAt: r.nextAttemptAt,
    error: r.error,
    httpStatus: r.httpStatus,
  );

  static Object? _decode(String s) {
    try {
      return jsonDecode(s);
    } on FormatException {
      return null;
    }
  }

  SimpleSelectStatement<$OutboxTable, OutboxRow> _outboxFor(String userId) => _db.select(_db.outbox)
    ..where((t) => t.userId.equals(userId))
    ..orderBy([(t) => OrderingTerm.asc(t.seq)]);

  @override
  Stream<List<OutboxItem>> watchOutbox(String userId) =>
      _outboxFor(userId).watch().map((rows) => rows.map(_toItem).toList());

  @override
  Future<List<OutboxItem>> outbox(String userId) async => (await _outboxFor(userId).get()).map(_toItem).toList();

  OutboxCompanion _companion(OutboxItem i) => OutboxCompanion(
    id: Value(i.id),
    userId: Value(i.userId),
    jobId: Value(i.jobId),
    kind: Value(i.kind.name),
    payload: Value(jsonEncode(i.payload)),
    localTimestamp: Value(i.localTimestamp),
    status: Value(i.status.name),
    attempts: Value(i.attempts),
    lastAttemptAt: Value(i.lastAttemptAt),
    nextAttemptAt: Value(i.nextAttemptAt),
    error: Value(i.error),
    httpStatus: Value(i.httpStatus),
  );

  @override
  Future<OutboxItem> addToOutbox(OutboxItem item) async {
    final seq = await _db.into(_db.outbox).insert(_companion(item));
    return item.copyWith(seq: seq);
  }

  @override
  Future<void> updateOutbox(OutboxItem item) =>
      (_db.update(_db.outbox)..where((t) => t.id.equals(item.id))).write(_companion(item));

  @override
  Future<void> removeFromOutbox(String id) => (_db.delete(_db.outbox)..where((t) => t.id.equals(id))).go();

  // ---- Media outbox ----

  MediaItem _toMedia(MediaRow r) => MediaItem(
    id: r.id,
    userId: r.userId,
    jobId: r.jobId,
    filePath: r.filePath,
    filename: r.filename,
    mimeType: r.mimeType,
    caption: r.caption,
    status: _enum(MediaStatus.values, r.status, MediaStatus.pending),
    attempts: r.attempts,
    lastAttemptAt: r.lastAttemptAt,
    nextAttemptAt: r.nextAttemptAt,
    error: r.error,
    createdAt: r.createdAt,
  );

  SimpleSelectStatement<$MediaOutboxTable, MediaRow> _mediaFor(String userId) => _db.select(_db.mediaOutbox)
    ..where((t) => t.userId.equals(userId))
    ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]);

  @override
  Stream<List<MediaItem>> watchMedia(String userId) =>
      _mediaFor(userId).watch().map((rows) => rows.map(_toMedia).toList());

  @override
  Future<List<MediaItem>> media(String userId) async => (await _mediaFor(userId).get()).map(_toMedia).toList();

  @override
  Future<void> putMedia(MediaItem i) => _db
      .into(_db.mediaOutbox)
      .insertOnConflictUpdate(
        MediaOutboxCompanion.insert(
          id: i.id,
          userId: i.userId,
          jobId: i.jobId,
          filePath: i.filePath,
          filename: i.filename,
          mimeType: i.mimeType,
          caption: Value(i.caption),
          status: i.status.name,
          attempts: Value(i.attempts),
          lastAttemptAt: Value(i.lastAttemptAt),
          nextAttemptAt: Value(i.nextAttemptAt),
          error: Value(i.error),
          createdAt: i.createdAt,
        ),
      );

  @override
  Future<void> removeMedia(String id) => (_db.delete(_db.mediaOutbox)..where((t) => t.id.equals(id))).go();

  // ---- Drafts ----

  DraftEntry _toDraft(DraftRow r) =>
      DraftEntry(userId: r.userId, key: r.key, jobId: r.jobId, json: r.json, updatedAt: r.updatedAt);

  @override
  Future<DraftEntry?> readDraft(String userId, String key) async {
    final row = await (_db.select(
      _db.drafts,
    )..where((t) => t.userId.equals(userId) & t.key.equals(key))).getSingleOrNull();
    return row == null ? null : _toDraft(row);
  }

  @override
  Future<void> writeDraft(DraftEntry e) => _db
      .into(_db.drafts)
      .insertOnConflictUpdate(
        DraftsCompanion.insert(key: e.key, userId: e.userId, jobId: e.jobId, json: e.json, updatedAt: e.updatedAt),
      );

  @override
  Future<void> removeDraft(String userId, String key) =>
      (_db.delete(_db.drafts)..where((t) => t.userId.equals(userId) & t.key.equals(key))).go();

  SimpleSelectStatement<$DraftsTable, DraftRow> _draftsFor(String userId) => _db.select(_db.drafts)
    ..where((t) => t.userId.equals(userId))
    ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]);

  @override
  Stream<List<DraftEntry>> watchDrafts(String userId) =>
      _draftsFor(userId).watch().map((rows) => rows.map(_toDraft).toList());

  @override
  Future<List<DraftEntry>> drafts(String userId) async => (await _draftsFor(userId).get()).map(_toDraft).toList();

  // ---- Settings ----

  @override
  Future<String?> readSetting(String key) => _db.readSetting(key);

  @override
  Future<void> writeSetting(String key, String value) => _db.writeSetting(key, value);

  @override
  Future<void> wipeUser(String userId) => _db.wipeUser(userId);
}

/// Where everything local lives. Widget tests override this with `MemoryLocalStore`.
final localStoreProvider = Provider<LocalStore>((ref) => DriftLocalStore(ref.watch(appDatabaseProvider)));
