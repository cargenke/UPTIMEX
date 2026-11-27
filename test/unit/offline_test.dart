import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uptimex/core/errors/failure.dart';
import 'package:uptimex/core/errors/result.dart';
import 'package:uptimex/core/network/dio_client.dart';
import 'package:uptimex/core/storage/token_storage.dart';
import 'package:uptimex/core/utils/clock.dart';
import 'package:uptimex/data/api/jobs_api.dart';
import 'package:uptimex/data/dto/job_detail_dto.dart';
import 'package:uptimex/data/local/memory_local_store.dart';
import 'package:uptimex/data/repositories/jobs_repository_impl.dart';
import 'package:uptimex/domain/entities/job.dart';
import 'package:uptimex/domain/entities/job_detail.dart';
import 'package:uptimex/domain/entities/job_status.dart';
import 'package:uptimex/domain/job_lifecycle.dart';
import 'package:uptimex/domain/repositories/jobs_repository.dart';
import 'package:uptimex/domain/sync/overlay.dart';
import 'package:uptimex/domain/sync/payloads.dart';
import 'package:uptimex/domain/sync/sync_models.dart';
import 'package:uptimex/features/technician/jobs/application/jobs_providers.dart';
import 'package:uptimex/features/technician/sync/application/sync_service.dart';

import '../helpers/fake_jobs_repository.dart';
import '../helpers/helpers.dart';

JobDetail realDetail() => JobDetailDto.fromBody(loadFixture('real/job_detail.json'))!.toEntity();

var _seq = 0;
OutboxItem change(
  MutationKind kind, {
  String job = '7',
  Map<String, Object?> payload = const {},
  MutationStatus status = MutationStatus.pending,
  DateTime? at,
}) => OutboxItem(
  id: 'i${++_seq}',
  seq: _seq,
  userId: 'u1',
  jobId: job,
  kind: kind,
  payload: payload,
  localTimestamp: at ?? DateTime(2026, 11, 12, 10),
  status: status,
);

void main() {
  group('overlay of unsent changes', () {
    final assigned = realDetail().copyWith(
      job: realDetail().job.copyWith(status: JobStatus.dispatched),
      timeline: const [],
      startedAt: null,
      actions: const JobActions(canStart: true, signatureRequired: true),
    );

    test('start offline: in progress, actions and a running timer', () {
      final d = applyPending(assigned, [change(MutationKind.start, at: DateTime(2026, 11, 12, 9))]);
      expect(d.job.status, JobStatus.inProgress);
      expect((d.actions.canPause, d.actions.canComplete, d.actions.canStart), (true, true, false));
      expect(d.actions.signatureRequired, isTrue);
      expect(WorkClock.from(d).workAt(DateTime(2026, 11, 12, 9, 30)), const Duration(minutes: 30));
    });

    test('start then pause: paused with the reason; the timer stopped', () {
      final d = applyPending(assigned, [
        change(MutationKind.start, at: DateTime(2026, 11, 12, 9)),
        change(MutationKind.pause, payload: {Payload.reason: 'Parts'}, at: DateTime(2026, 11, 12, 9, 20)),
      ]);
      expect((d.job.status, d.pauseReason, d.actions.canResume), (JobStatus.paused, 'Parts', true));
      expect(WorkClock.from(d).workAt(DateTime(2026, 11, 12, 12)), const Duration(minutes: 20));
    });

    test('parts added offline show; removed ones disappear; the report shows', () {
      final d = applyPending(realDetail(), [
        change(
          MutationKind.addPart,
          payload: {
            Payload.tempId: 'local-1',
            Payload.productId: '696',
            Payload.name: 'Belt',
            Payload.quantity: 2,
            Payload.price: 100,
          },
        ),
        change(
          MutationKind.saveReport,
          payload: {
            Payload.report: {'technician_notes': 'Fixed', 'work_minutes': 30},
          },
        ),
      ]);
      expect((d.parts.single.id, d.parts.single.name, d.parts.single.total), ('local-1', 'Belt', 200.0));
      expect((d.report.technicianNotes, d.report.workMinutes), ('Fixed', 30));
      final removed = applyPending(d, [
        change(MutationKind.removePart, payload: {Payload.partId: 'local-1'}),
      ]);
      expect(removed.parts, isEmpty);
    });

    test('complete offline: completed and read-only', () {
      final d = applyPending(realDetail(), [change(MutationKind.complete)]);
      expect((d.job.status, d.actions.canPause, d.actions.canComplete), (JobStatus.completed, false, false));
    });

    test('rejected changes and other jobs are not applied', () {
      final d = applyPending(assigned, [
        change(MutationKind.start, status: MutationStatus.conflict),
        change(MutationKind.complete, job: '9'),
      ]);
      expect(d.job.status, JobStatus.dispatched);
    });

    test('list items: status only', () {
      const job = Job(id: '7', status: JobStatus.dispatched, statusLabel: 'Dispatched');
      final j = applyPendingToJob(job, [change(MutationKind.start), change(MutationKind.pause)]);
      expect((j.status, j.statusLabel), (JobStatus.paused, null));
      expect(identical(applyPendingToJob(job, const []), job), isTrue);
    });
  });

  group('banner priority (one at a time)', () {
    final failed = change(MutationKind.start, status: MutationStatus.failed);
    final conflict = change(MutationKind.start, status: MutationStatus.conflict);
    final pending = change(MutationKind.start);
    MediaItem media(MediaStatus s) => MediaItem(
      id: 'm',
      userId: 'u1',
      jobId: '7',
      filePath: 'x',
      filename: 'x',
      mimeType: 'image/jpeg',
      createdAt: DateTime(2026),
      status: s,
    );

    test('failed > conflict > offline > pending uploads > syncing > synced', () {
      expect(
        pickBanner(SyncStatus(offline: true, changes: [conflict, failed], photos: [media(MediaStatus.pending)])),
        SyncBannerKind.failed,
      );
      expect(pickBanner(SyncStatus(offline: true, changes: [conflict, pending])), SyncBannerKind.conflict);
      expect(
        pickBanner(SyncStatus(offline: true, changes: [pending], photos: [media(MediaStatus.pending)])),
        SyncBannerKind.offline,
      );
      expect(
        pickBanner(SyncStatus(changes: [pending], photos: [media(MediaStatus.pending)])),
        SyncBannerKind.pendingUploads,
      );
      expect(pickBanner(SyncStatus(changes: [pending])), SyncBannerKind.syncing);
      expect(pickBanner(const SyncStatus(), justSynced: true), SyncBannerKind.synced);
      expect(pickBanner(const SyncStatus()), isNull);
    });

    test('a missing photo counts as failed', () {
      expect(pickBanner(SyncStatus(photos: [media(MediaStatus.missing)])), SyncBannerKind.failed);
    });
  });

  group('cached, then fresh (stale-while-revalidate)', () {
    late FakeJobsRepository fake;
    late ProviderContainer c;
    final now = DateTime(2026, 11, 12, 12);

    setUp(() {
      fake = FakeJobsRepository();
      c = ProviderContainer(
        retry: (_, _) => null,
        overrides: [
          jobsRepositoryProvider.overrideWithValue(fake),
          clockProvider.overrideWithValue(() => now),
          ...offlineOverrides(),
        ],
      );
      addTearDown(c.dispose);
    });

    test('shows the cached copy at once, then the server copy', () async {
      fake.cachedSummaryValue = (value: const DaySummary(toDo: 9), storedAt: now.subtract(const Duration(hours: 1)));
      final seen = <int?>[];
      c.listen(summaryProvider, (_, v) => seen.add(v.value?.toDo), fireImmediately: true);
      await pumpEventQueue();
      expect(seen.whereType<int>(), [9, 0]); // cached 9, then the REAL summary (to_do 0)
    });

    test('a fresh cache (just synced) is not re-fetched', () async {
      fake.cachedSummaryValue = (value: const DaySummary(toDo: 9), storedAt: now.subtract(const Duration(seconds: 2)));
      expect((await c.read(summaryProvider.future)).toDo, 9);
      await pumpEventQueue();
      expect(fake.calls, isEmpty);
    });

    test('offline with a cache: the cached copy stays (no error)', () async {
      fake
        ..cachedDetails['7'] = (value: realDetail(), storedAt: now.subtract(const Duration(days: 1)))
        ..details['7'] = const Err(NetworkFailure(NetworkIssue.noConnection));
      final sub = c.listen(jobDetailBaseProvider('7'), (_, _) {});
      addTearDown(sub.close);
      expect((await c.read(jobDetailBaseProvider('7').future)).job.number, 'FSJ-202611-0002');
      await pumpEventQueue();
      await c.read(jobDetailBaseProvider('7').notifier).refresh();
      expect(c.read(jobDetailBaseProvider('7')).hasError, isFalse);
      expect(fake.calls.where((x) => x == 'job:7'), hasLength(2)); // revalidate + refresh
    });

    test('offline with nothing cached: the error shows', () async {
      fake.pages[JobFilter.active] = [const Err(NetworkFailure(NetworkIssue.noConnection))];
      final sub = c.listen(jobsListProvider(JobFilter.active), (_, _) {});
      addTearDown(sub.close);
      await expectLater(c.read(jobsListProvider(JobFilter.active).future), throwsA(isA<NetworkFailure>()));
    });
  });

  test('JobsApi stores each read on the phone and reads it back', () async {
    final store = MemoryLocalStore();
    final adapter = FakeAdapter(
      (o) => (
        status: 200,
        body: switch (o.path) {
          '/summary' => loadFixture('real/summary.json'),
          '/jobs' => loadFixture('real/jobs_active.json'),
          _ => loadFixture('real/job_detail.json'),
        },
      ),
    );
    final repo = JobsRepositoryImpl(
      JobsApi(
        createDio(config: testConfig, tokenStorage: InMemoryTokenStorage('t'), onUnauthorized: () {}, adapter: adapter),
        cache: store,
        clock: () => DateTime(2026, 11, 12),
      ),
    );
    expect(await repo.cachedJob('7'), isNull);
    await repo.summary();
    await repo.jobs(JobFilter.active);
    await repo.job('7');
    expect(store.cache.keys, containsAll(['summary', 'jobs:active:1', 'job:7']));
    expect((await repo.cachedSummary())!.value.inProgress, 2);
    expect((await repo.cachedJobs(JobFilter.active))!.value.items.first.number, 'FSJ-202611-0002');
    final cached = (await repo.cachedJob('7'))!;
    expect((cached.value.job.id, cached.storedAt), ('7', DateTime(2026, 11, 12)));
  });
}
