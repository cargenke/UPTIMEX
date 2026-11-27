import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uptimex/background_sync.dart';
import 'package:uptimex/core/network/network_monitor.dart';
import 'package:uptimex/core/utils/clock.dart';
import 'package:uptimex/data/local/drift_local_store.dart';
import 'package:uptimex/data/repositories/jobs_repository_impl.dart';
import 'package:uptimex/data/sync/media_files.dart';
import 'package:uptimex/data/sync/sync_engine.dart';
import 'package:uptimex/domain/sync/sync_models.dart';
import 'package:uptimex/features/technician/jobs/application/jobs_providers.dart';
import 'package:uptimex/features/technician/sync/application/sync_providers.dart';

/// Gap between requests while replaying (the API allows 60 a minute). Tests use zero.
final syncThrottleProvider = Provider<Duration>((ref) => const Duration(milliseconds: 1100));

class EngineStateController extends Notifier<EngineState> {
  @override
  EngineState build() => const EngineState();

  // ignore: use_setters_to_change_properties, a method reads better as the engine's callback
  void set(EngineState s) => state = s;
}

final engineStateProvider = NotifierProvider<EngineStateController, EngineState>(EngineStateController.new);

final syncEngineProvider = Provider<SyncEngine>((ref) {
  final engine = SyncEngine(
    store: ref.watch(localStoreProvider),
    remote: ref.watch(jobsRepositoryProvider),
    files: ref.watch(mediaFilesProvider),
    userKey: () => ref.read(currentUserKeyProvider),
    isOnline: () => ref.read(networkMonitorProvider).isOnline(),
    clock: () => ref.read(clockProvider)(),
    throttle: ref.watch(syncThrottleProvider),
    onJobChanged: (jobId) {
      if (ref.mounted) invalidateJob(ref, jobId);
    },
    onState: (s) {
      if (ref.mounted) ref.read(engineStateProvider.notifier).set(s);
    },
  );
  ref.onDispose(engine.dispose);
  return engine;
});

/// Starts a sync on every trigger: sign-in (which also lifts a 401 pause), the
/// network coming back, the app returning to the foreground, and once a minute
/// (for backoff retries). Watched by the app root.
///
/// TODO(Phase 7): background sync with workmanager. iOS background time is
/// best-effort, so these foreground triggers are the real mechanism.
final syncTriggersProvider = Provider<void>((ref) {
  final engine = ref.watch(syncEngineProvider);
  // Keep the queue streams live for the whole session: the overlay of unsent
  // changes reads them, and a stream watched only through another provider can
  // be paused by Riverpod.
  ref
    ..listen(outboxProvider, (_, _) {})
    ..listen(mediaOutboxProvider, (_, _) {});
  // Never start inside a provider build: the engine updates other providers.
  void later(Future<void> Function() f) => unawaited(Future.microtask(f));

  ref
    ..listen(currentUserKeyProvider, (prev, next) {
      if (next != null) later(engine.resumeAfterSignIn);
    }, fireImmediately: true)
    ..listen(deviceOnlineProvider, (prev, next) {
      if (next.value == true && prev?.value != true) later(engine.syncNow);
    });
  // The heartbeat tells the background task the app is open and syncing itself.
  final store = ref.watch(localStoreProvider);
  Future<void> beat() =>
      store.writeSetting(kForegroundHeartbeatKey, DateTime.now().toIso8601String()).catchError((Object _) {});
  later(beat);
  final lifecycle = AppLifecycleListener(
    onResume: () {
      later(beat);
      later(engine.syncNow);
    },
  );
  final timer = Timer.periodic(const Duration(minutes: 1), (_) {
    later(beat);
    later(engine.syncNow);
  });
  ref.onDispose(() {
    lifecycle.dispose();
    timer.cancel();
  });
});

/// Everything the banners and the Sync screen need.
@immutable
class SyncStatus {
  const SyncStatus({
    this.offline = false,
    this.changes = const [],
    this.photos = const [],
    this.running = false,
    this.sessionPaused = false,
    this.lastSyncedAt,
  });

  final bool offline;
  final List<OutboxItem> changes;
  final List<MediaItem> photos;
  final bool running;
  final bool sessionPaused;
  final DateTime? lastSyncedAt;

  List<OutboxItem> get failedChanges => changes.where((c) => c.status == MutationStatus.failed).toList();
  List<OutboxItem> get conflicts => changes.where((c) => c.status == MutationStatus.conflict).toList();
  int get pendingChanges => changes.where((c) => !c.isBlocked).length;
  List<MediaItem> get failedPhotos =>
      photos.where((p) => p.status == MediaStatus.failed || p.status == MediaStatus.missing).toList();
  int get pendingPhotos => photos.length - failedPhotos.length;
  int get unsent => changes.length + photos.length;
}

final syncStatusProvider = Provider<SyncStatus>((ref) {
  final engine = ref.watch(engineStateProvider);
  final device = ref.watch(deviceOnlineProvider).value;
  final reachable = ref.watch(reachabilityProvider);
  return SyncStatus(
    offline: device == false || reachable == false,
    changes: ref.watch(outboxProvider).value ?? const [],
    photos: ref.watch(mediaOutboxProvider).value ?? const [],
    running: engine.running,
    sessionPaused: engine.sessionPaused,
    lastSyncedAt: engine.lastSyncedAt,
  );
});

/// The connectivity banners, in the spec's priority order. Only one shows at a time.
enum SyncBannerKind { failed, conflict, offline, pendingUploads, syncing, synced }

/// [justSynced]: the queue emptied in the last few seconds ("All changes synced").
SyncBannerKind? pickBanner(SyncStatus s, {bool justSynced = false}) {
  if (s.failedChanges.isNotEmpty || s.failedPhotos.isNotEmpty) return SyncBannerKind.failed;
  if (s.conflicts.isNotEmpty) return SyncBannerKind.conflict;
  if (s.offline) return SyncBannerKind.offline;
  if (s.pendingPhotos > 0) return SyncBannerKind.pendingUploads;
  if (s.pendingChanges > 0) return SyncBannerKind.syncing;
  if (justSynced) return SyncBannerKind.synced;
  return null;
}
