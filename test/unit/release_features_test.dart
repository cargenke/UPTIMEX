import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:mocktail/mocktail.dart';
import 'package:uptimex/background_sync.dart';
import 'package:uptimex/core/network/network_monitor.dart';
import 'package:uptimex/data/local/drift_local_store.dart';
import 'package:uptimex/data/local/memory_local_store.dart';
import 'package:uptimex/data/repositories/auth_repository_impl.dart';
import 'package:uptimex/data/repositories/jobs_repository_impl.dart';
import 'package:uptimex/data/sync/image_disk_cache.dart';
import 'package:uptimex/data/sync/media_files.dart';
import 'package:uptimex/domain/entities/user.dart';
import 'package:uptimex/domain/repositories/auth_repository.dart';
import 'package:uptimex/domain/sync/sync_models.dart';
import 'package:uptimex/features/technician/photos/application/photo_stamp.dart';
import 'package:uptimex/features/technician/photos/application/photos_providers.dart';
import 'package:uptimex/features/technician/sync/application/sync_service.dart';

import '../helpers/fake_jobs_repository.dart';
import '../helpers/helpers.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

Uint8List jpeg(int w, int h) => img.encodeJpg(img.Image(width: w, height: h));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('image disk cache', () {
    test('read / write / clear; keys are made file-safe', () {
      final cache = ImageDiskCache(Directory.systemTemp.createTempSync('uptimex_img_'));
      final key = ImageDiskCache.photoKey('7', 'a/b:c');
      expect(cache.read(key), isNull);
      cache.write(key, Uint8List.fromList([1, 2, 3]));
      expect(cache.read(key), [1, 2, 3]);
      expect(cache.dir.listSync().single.path, endsWith('photo_7_a_b_c'));
      cache.clear();
      expect(cache.read(key), isNull);
    });

    test('photos load from disk after the first download (offline, no re-download)', () async {
      final cache = ImageDiskCache(Directory.systemTemp.createTempSync('uptimex_img_'));
      ProviderContainer open(FakeJobsRepository fake) => ProviderContainer(
        overrides: [jobsRepositoryProvider.overrideWithValue(fake), imageDiskCacheProvider.overrideWithValue(cache)],
      );
      final first = FakeJobsRepository();
      final c1 = open(first);
      addTearDown(c1.dispose);
      await c1.read(jobPhotoBytesProvider((jobId: '7', photoId: '1')).future);
      expect(first.calls, ['photo:7:1']);

      final second = FakeJobsRepository(); // a new session
      final c2 = open(second);
      addTearDown(c2.dispose);
      expect(await c2.read(jobPhotoBytesProvider((jobId: '7', photoId: '1')).future), kTinyPng);
      expect(second.calls, isEmpty);
    });
  });

  group('photo stamp', () {
    test('text: job number and time', () {
      expect(stampText(jobNumber: 'FSJ-1', at: DateTime(2026, 11, 12, 9, 5)), 'FSJ-1 · 12 Nov 2026 09:05');
      expect(stampText(jobNumber: null, at: DateTime(2026, 11, 12, 9, 5)), '12 Nov 2026 09:05');
    });

    test('draws a band of light text at the bottom; same size; still a JPEG', () {
      final out = stampPhoto(jpeg(800, 600), 'FSJ-1 · 12 Nov 2026 09:05');
      final decoded = img.decodeJpg(out)!;
      expect((decoded.width, decoded.height), (800, 600));
      // Some pixels in the band are now light (the text); the top is untouched (black).
      final band = [for (var x = 0; x < 400; x++) decoded.getPixel(x, 600 - 20).r];
      expect(band.any((v) => v > 128), isTrue);
      expect(decoded.getPixel(10, 10).r, lessThan(20));
    });

    test('an image it cannot read is returned unchanged', () {
      final junk = Uint8List.fromList([1, 2, 3]);
      expect(identical(stampPhoto(junk, 'x'), junk), isTrue);
    });
  });

  group('background sync', () {
    late MemoryLocalStore store;
    late FakeJobsRepository jobs;
    late MockAuthRepository auth;

    setUp(() async {
      store = MemoryLocalStore();
      jobs = FakeJobsRepository();
      auth = MockAuthRepository();
      when(() => auth.hasToken()).thenAnswer((_) async => true);
      when(() => auth.cachedUser()).thenAnswer((_) async => const User(id: 'u1', name: 'Jane'));
      await store.addToOutbox(
        OutboxItem(
          id: 'a',
          seq: 0,
          userId: 'u1',
          jobId: '7',
          kind: MutationKind.start,
          payload: const {},
          localTimestamp: DateTime(2026, 11, 12),
        ),
      );
    });

    Future<bool> run() => runBackgroundSync(
      config: testConfig,
      media: MediaFiles(Directory.systemTemp.createTempSync('uptimex_bg_')),
      overrides: [
        localStoreProvider.overrideWithValue(store),
        authRepositoryProvider.overrideWithValue(auth),
        jobsRepositoryProvider.overrideWithValue(jobs),
        networkMonitorProvider.overrideWithValue(FakeNetworkMonitor()),
        syncThrottleProvider.overrideWithValue(Duration.zero),
      ],
    );

    test('replays the queue as the technician last seen on this phone', () async {
      expect(await run(), isTrue);
      expect(jobs.calls, ['start:7', 'job:7']);
      expect(await store.outbox('u1'), isEmpty);
    });

    test('skips while the app is open (it syncs itself)', () async {
      await store.writeSetting(kForegroundHeartbeatKey, DateTime.now().toIso8601String());
      expect(await run(), isTrue);
      expect(jobs.calls, isEmpty);
    });

    test('a stale heartbeat (app closed) does not block it', () async {
      final old = DateTime.now().subtract(const Duration(minutes: 30));
      await store.writeSetting(kForegroundHeartbeatKey, old.toIso8601String());
      expect(await run(), isTrue);
      expect(jobs.calls, contains('start:7'));
    });

    test('signed out: does nothing', () async {
      when(() => auth.hasToken()).thenAnswer((_) async => false);
      expect(await run(), isTrue);
      expect(jobs.calls, isEmpty);
    });
  });
}
