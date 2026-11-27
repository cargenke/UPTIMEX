import 'dart:async';
import 'dart:io';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:path_provider/path_provider.dart';
import 'package:uptimex/core/config/app_config.dart';
import 'package:uptimex/data/local/drift_local_store.dart';
import 'package:uptimex/data/repositories/auth_repository_impl.dart';
import 'package:uptimex/data/sync/media_files.dart';
import 'package:uptimex/features/auth/application/auth_controller.dart';
import 'package:uptimex/features/technician/sync/application/sync_providers.dart';
import 'package:uptimex/features/technician/sync/application/sync_service.dart';
import 'package:workmanager/workmanager.dart';

/// The periodic background sync task (Android WorkManager).
const kBackgroundSyncTask = 'uptimex.sync';

/// The foreground app writes this every minute; the background task skips its
/// run while the app is open (two isolates must not replay the queue at once).
const kForegroundHeartbeatKey = 'foreground_heartbeat';

/// How recent a heartbeat means "the app is open".
const kForegroundFresh = Duration(minutes: 2);

bool get _supported => !kIsWeb && Platform.isAndroid;

/// Sets up WorkManager once at app start. Nothing is scheduled here: the periodic
/// task is registered only while a technician is signed in (see
/// [backgroundSyncForRoleProvider]). Android only: on iOS, background tasks need
/// Xcode setup (BGTaskScheduler identifiers and AppDelegate registration, see the
/// README). The foreground triggers remain the main mechanism on both platforms.
Future<void> initializeBackgroundSync() async {
  if (!_supported) return;
  try {
    await Workmanager().initialize(backgroundSyncDispatcher);
  } on Object catch (e) {
    // Never block app start on this; foreground sync still works.
    debugPrint('Background sync not initialised: $e');
  }
}

/// Schedules or cancels the periodic background sync.
abstract interface class BackgroundScheduler {
  Future<void> register();
  Future<void> cancel();
}

class WorkmanagerScheduler implements BackgroundScheduler {
  const WorkmanagerScheduler();

  @override
  Future<void> register() async {
    if (!_supported) return;
    try {
      await Workmanager().registerPeriodicTask(
        kBackgroundSyncTask,
        kBackgroundSyncTask,
        frequency: const Duration(minutes: 15), // the Android minimum
        constraints: Constraints(networkType: NetworkType.connected),
        existingWorkPolicy: ExistingPeriodicWorkPolicy.update,
      );
    } on Object catch (e) {
      debugPrint('Background sync not registered: $e');
    }
  }

  @override
  Future<void> cancel() async {
    if (!_supported) return;
    try {
      await Workmanager().cancelByUniqueName(kBackgroundSyncTask);
    } on Object catch (e) {
      debugPrint('Background sync not cancelled: $e');
    }
  }
}

final backgroundSchedulerProvider = Provider<BackgroundScheduler>((ref) => const WorkmanagerScheduler());

/// Background sync is for technicians only (MASTER_PROMPT_v6): registered when a
/// technician is signed in, cancelled when a customer is signed in or nobody is.
/// (A technician's unsent work stays on the phone and syncs after they sign in again.)
final backgroundSyncForRoleProvider = Provider<void>((ref) {
  final scheduler = ref.watch(backgroundSchedulerProvider);
  ref.listen(authControllerProvider, (prev, next) {
    switch (next) {
      case Authenticated() when prev is! Authenticated:
        unawaited(scheduler.register());
      case CustomerSignedIn() || Unauthenticated() when prev is! CustomerSignedIn && prev is! Unauthenticated:
        unawaited(scheduler.cancel());
      case _:
        break;
    }
  }, fireImmediately: true);
});

@pragma('vm:entry-point')
void backgroundSyncDispatcher() {
  Workmanager().executeTask((task, _) async {
    if (task != kBackgroundSyncTask) return true;
    return runBackgroundSync();
  });
}

/// One background sync: replays the queue and uploads waiting photos with the
/// saved token, as the technician whose profile was last seen on this phone.
/// Returns false only on an unexpected error (WorkManager then retries later).
/// [config], [media] and [overrides] are for tests.
Future<bool> runBackgroundSync({AppConfig? config, MediaFiles? media, List<Override> overrides = const []}) async {
  WidgetsFlutterBinding.ensureInitialized();
  DartPluginRegistrant.ensureInitialized();
  final base = <Override>[
    appConfigProvider.overrideWithValue(config ?? AppConfig.fromEnvironment()),
    mediaFilesProvider.overrideWithValue(
      media ?? MediaFiles(Directory('${(await getApplicationSupportDirectory()).path}${Platform.pathSeparator}outbox')),
    ),
  ];
  ProviderContainer open(List<Override> extra) =>
      ProviderContainer(retry: (_, _) => null, overrides: [...base, ...extra, ...overrides]);

  // First: is the app open, and who is signed in?
  final probe = open(const []);
  String? userKey;
  try {
    final beat = DateTime.tryParse(await probe.read(localStoreProvider).readSetting(kForegroundHeartbeatKey) ?? '');
    if (beat != null && DateTime.now().difference(beat) < kForegroundFresh) return true; // the app syncs itself
    final auth = probe.read(authRepositoryProvider);
    final user = await auth.cachedUser();
    if (user == null || !await auth.hasToken()) return true; // signed out: nothing to send
    userKey = userKeyFor(user);
  } on Object catch (e) {
    debugPrint('Background sync check failed: $e');
    return false;
  } finally {
    probe.dispose();
  }

  // Then the same sync engine the app uses, as that technician.
  final c = open([currentUserKeyProvider.overrideWithValue(userKey)]);
  try {
    await c.read(syncEngineProvider).syncNow();
    return true;
  } on Object catch (e) {
    debugPrint('Background sync failed: $e');
    return false;
  } finally {
    c.dispose();
  }
}
