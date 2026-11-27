import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uptimex/app.dart';
import 'package:uptimex/background_sync.dart';
import 'package:uptimex/core/config/app_config.dart';
import 'package:uptimex/data/sync/image_disk_cache.dart';
import 'package:uptimex/data/sync/media_files.dart';

/// Run with a flavor and its env file, e.g.:
///   flutter run --flavor dev --dart-define-from-file=env/dev.json
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Release builds print nothing (no tokens or customer data in device logs).
  if (kReleaseMode) {
    debugPrint = (message, {wrapWidth}) {};
  }

  final config = AppConfig.fromEnvironment();
  // Photos wait here for upload: app storage, which the OS doesn't clear like the temp cache.
  final support = await getApplicationSupportDirectory();
  final media = MediaFiles(Directory('${support.path}${Platform.pathSeparator}outbox'));
  final cache = await getApplicationCacheDirectory();
  final images = ImageDiskCache(Directory('${cache.path}${Platform.pathSeparator}images'));

  // Replays the queue every ~15 minutes while the app is closed (Android). The task
  // itself is only scheduled while a technician is signed in (backgroundSyncForRoleProvider).
  await initializeBackgroundSync();

  runApp(
    ProviderScope(
      // No automatic retries. Failures show a Retry button, pull to refresh works,
      // and the sync engine owns retrying writes.
      retry: (_, _) => null,
      overrides: [
        appConfigProvider.overrideWithValue(config),
        mediaFilesProvider.overrideWithValue(media),
        imageDiskCacheProvider.overrideWithValue(images),
      ],
      child: const UptimeXApp(),
    ),
  );
}
