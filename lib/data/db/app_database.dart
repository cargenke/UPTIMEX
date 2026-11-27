import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

part 'app_database.g.dart';

/// Raw API response bodies (JSON), keyed by request, for offline reads.
/// Raw bodies are cached rather than parsed models so the defensive DTO parsing
/// stays the single place that understands the API.
@DataClassName('CacheRow')
class CacheEntries extends Table {
  TextColumn get key => text()();
  TextColumn get body => text()();
  DateTimeColumn get storedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}

/// The mutation queue: start, pause, resume, save report, add/remove part, complete.
/// Rows are deleted once the server accepts them.
@DataClassName('OutboxRow')
class Outbox extends Table {
  /// Replay order.
  IntColumn get seq => integer().autoIncrement()();
  TextColumn get id => text().unique()();
  TextColumn get userId => text()();
  TextColumn get jobId => text()();
  TextColumn get kind => text()();
  TextColumn get payload => text()();

  /// When the technician did it (kept; not sent until the API accepts a timestamp).
  DateTimeColumn get localTimestamp => dateTime()();
  IntColumn get attempts => integer().withDefault(const Constant(0))();
  DateTimeColumn get lastAttemptAt => dateTime().nullable()();
  DateTimeColumn get nextAttemptAt => dateTime().nullable()();

  /// pending | sending | failed | conflict
  TextColumn get status => text()();
  TextColumn get error => text().nullable()();
  IntColumn get httpStatus => integer().nullable()();
}

/// The media outbox: one row per photo, copied to app storage when taken.
@DataClassName('MediaRow')
class MediaOutbox extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text()();
  TextColumn get jobId => text()();
  TextColumn get filePath => text()();
  TextColumn get filename => text()();
  TextColumn get mimeType => text()();
  TextColumn get caption => text().nullable()();

  /// pending | uploading | failed | missing (uploaded rows are deleted)
  TextColumn get status => text()();
  IntColumn get attempts => integer().withDefault(const Constant(0))();
  DateTimeColumn get lastAttemptAt => dateTime().nullable()();
  DateTimeColumn get nextAttemptAt => dateTime().nullable()();
  TextColumn get error => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Local drafts: the completion report, the signature, and recovered work after a conflict.
@DataClassName('DraftRow')
class Drafts extends Table {
  /// `report:<jobId>`, `signature:<jobId>` or `recovered:<jobId>:<millis>`.
  TextColumn get key => text()();
  TextColumn get userId => text()();
  TextColumn get jobId => text()();
  TextColumn get json => text()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {userId, key};
}

@DataClassName('SettingRow')
class Settings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}

@DriftDatabase(tables: [CacheEntries, Outbox, MediaOutbox, Drafts, Settings])
class AppDatabase extends _$AppDatabase {
  // Shared across isolates: the background sync (WorkManager) opens the same database.
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'uptimex', native: const DriftNativeOptions(shareAcrossIsolates: true)));

  @override
  int get schemaVersion => 1;

  // ---- Cache ----

  Future<CacheRow?> readCache(String key) => (select(cacheEntries)..where((t) => t.key.equals(key))).getSingleOrNull();

  Future<void> writeCache(String key, String body, DateTime at) =>
      into(cacheEntries).insertOnConflictUpdate(CacheEntriesCompanion.insert(key: key, body: body, storedAt: at));

  Future<void> clearCache() => delete(cacheEntries).go();

  // ---- Settings ----

  Future<String?> readSetting(String key) async =>
      (await (select(settings)..where((t) => t.key.equals(key))).getSingleOrNull())?.value;

  Future<void> writeSetting(String key, String value) =>
      into(settings).insertOnConflictUpdate(SettingsCompanion.insert(key: key, value: value));

  // ---- Wipe on explicit sign-out ----

  /// Deletes everything belonging to [userId], plus the shared response cache.
  Future<void> wipeUser(String userId) => transaction(() async {
    await clearCache();
    await (delete(outbox)..where((t) => t.userId.equals(userId))).go();
    await (delete(mediaOutbox)..where((t) => t.userId.equals(userId))).go();
    await (delete(drafts)..where((t) => t.userId.equals(userId))).go();
  });
}

/// The app's database. Tests override this with `AppDatabase(NativeDatabase.memory())`.
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});
