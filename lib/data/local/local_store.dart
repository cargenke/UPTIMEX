import 'package:uptimex/domain/sync/sync_models.dart';

/// A cached API response body.
typedef CachedBody = ({String body, DateTime storedAt});

/// Everything the app keeps on the phone: the response cache, the mutation
/// queue, the media outbox, drafts and settings.
///
/// The app uses `DriftLocalStore` (SQLite). Widget tests use `MemoryLocalStore`:
/// drift's database calls never complete inside a widget test's fake clock.
abstract interface class LocalStore {
  // ---- Response cache ----
  Future<CachedBody?> readCache(String key);
  Future<void> writeCache(String key, String body, DateTime at);

  /// Deletes every cached response (any session ending: data is not left for the next user).
  Future<void> clearCache();

  // ---- Mutation queue ----
  Stream<List<OutboxItem>> watchOutbox(String userId);
  Future<List<OutboxItem>> outbox(String userId);

  /// Inserts at the end of the queue; the store assigns `seq`.
  Future<OutboxItem> addToOutbox(OutboxItem item);
  Future<void> updateOutbox(OutboxItem item);
  Future<void> removeFromOutbox(String id);

  // ---- Media outbox ----
  Stream<List<MediaItem>> watchMedia(String userId);
  Future<List<MediaItem>> media(String userId);
  Future<void> putMedia(MediaItem item);
  Future<void> removeMedia(String id);

  // ---- Drafts ----
  Future<DraftEntry?> readDraft(String userId, String key);
  Future<void> writeDraft(DraftEntry entry);
  Future<void> removeDraft(String userId, String key);
  Stream<List<DraftEntry>> watchDrafts(String userId);
  Future<List<DraftEntry>> drafts(String userId);

  // ---- Settings ----
  Future<String?> readSetting(String key);
  Future<void> writeSetting(String key, String value);

  /// Explicit sign-out: deletes the user's queue, outbox, drafts and the cache.
  Future<void> wipeUser(String userId);
}
