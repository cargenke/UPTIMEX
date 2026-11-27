import 'dart:async';

import 'package:uptimex/data/local/local_store.dart';
import 'package:uptimex/domain/sync/sync_models.dart';

/// [LocalStore] in memory. Used by widget tests (drift can't run inside their
/// fake clock), and behaves like [LocalStore]'s SQLite version: ordered queue,
/// watch streams that emit the current value first.
class MemoryLocalStore implements LocalStore {
  final Map<String, CachedBody> _cache = {};
  final List<OutboxItem> _outbox = [];
  final Map<String, MediaItem> _media = {};
  final Map<(String, String), DraftEntry> _drafts = {};
  final Map<String, String> _settings = {};
  int _seq = 0;

  final _changes = StreamController<void>.broadcast(sync: true);

  void _changed() => _changes.add(null);

  // Subscribe before emitting the current value: a listener such as `.first`
  // cancels as soon as that value arrives, and the cancel must reach `sub`.
  Stream<T> _watch<T>(T Function() read) => Stream.multi((c) {
    final sub = _changes.stream.listen((_) => c.add(read()));
    c
      ..onCancel = sub.cancel
      ..add(read());
  });

  // ---- Response cache ----

  @override
  Future<CachedBody?> readCache(String key) async => _cache[key];

  @override
  Future<void> writeCache(String key, String body, DateTime at) async => _cache[key] = (body: body, storedAt: at);

  @override
  Future<void> clearCache() async => _cache.clear();

  /// Test helper: what is cached.
  Map<String, CachedBody> get cache => Map.unmodifiable(_cache);

  // ---- Mutation queue ----

  List<OutboxItem> _outboxFor(String userId) => [
    for (final i in _outbox)
      if (i.userId == userId) i,
  ]..sort((a, b) => a.seq.compareTo(b.seq));

  @override
  Stream<List<OutboxItem>> watchOutbox(String userId) => _watch(() => _outboxFor(userId));

  @override
  Future<List<OutboxItem>> outbox(String userId) async => _outboxFor(userId);

  @override
  Future<OutboxItem> addToOutbox(OutboxItem item) async {
    final stored = item.copyWith(seq: ++_seq);
    _outbox.add(stored);
    _changed();
    return stored;
  }

  @override
  Future<void> updateOutbox(OutboxItem item) async {
    final i = _outbox.indexWhere((o) => o.id == item.id);
    if (i < 0) return;
    _outbox[i] = item.copyWith(seq: _outbox[i].seq);
    _changed();
  }

  @override
  Future<void> removeFromOutbox(String id) async {
    _outbox.removeWhere((o) => o.id == id);
    _changed();
  }

  // ---- Media outbox ----

  List<MediaItem> _mediaFor(String userId) => [
    for (final m in _media.values)
      if (m.userId == userId) m,
  ]..sort((a, b) => a.createdAt.compareTo(b.createdAt));

  @override
  Stream<List<MediaItem>> watchMedia(String userId) => _watch(() => _mediaFor(userId));

  @override
  Future<List<MediaItem>> media(String userId) async => _mediaFor(userId);

  @override
  Future<void> putMedia(MediaItem item) async {
    _media[item.id] = item;
    _changed();
  }

  @override
  Future<void> removeMedia(String id) async {
    _media.remove(id);
    _changed();
  }

  // ---- Drafts ----

  @override
  Future<DraftEntry?> readDraft(String userId, String key) async => _drafts[(userId, key)];

  @override
  Future<void> writeDraft(DraftEntry entry) async {
    _drafts[(entry.userId, entry.key)] = entry;
    _changed();
  }

  @override
  Future<void> removeDraft(String userId, String key) async {
    _drafts.remove((userId, key));
    _changed();
  }

  List<DraftEntry> _draftsFor(String userId) => [
    for (final d in _drafts.values)
      if (d.userId == userId) d,
  ]..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

  @override
  Stream<List<DraftEntry>> watchDrafts(String userId) => _watch(() => _draftsFor(userId));

  @override
  Future<List<DraftEntry>> drafts(String userId) async => _draftsFor(userId);

  // ---- Settings ----

  @override
  Future<String?> readSetting(String key) async => _settings[key];

  @override
  Future<void> writeSetting(String key, String value) async => _settings[key] = value;

  @override
  Future<void> wipeUser(String userId) async {
    _cache.clear();
    _outbox.removeWhere((o) => o.userId == userId);
    _media.removeWhere((_, m) => m.userId == userId);
    _drafts.removeWhere((k, _) => k.$1 == userId);
    _changed();
  }
}
