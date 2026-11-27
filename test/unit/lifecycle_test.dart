import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uptimex/core/errors/failure.dart';
import 'package:uptimex/core/errors/result.dart';
import 'package:uptimex/core/network/dio_client.dart';
import 'package:uptimex/core/storage/token_storage.dart';
import 'package:uptimex/data/api/jobs_api.dart';
import 'package:uptimex/data/dto/job_detail_dto.dart';
import 'package:uptimex/data/repositories/jobs_repository_impl.dart';
import 'package:uptimex/data/sync/sync_engine.dart';
import 'package:uptimex/domain/entities/job.dart';
import 'package:uptimex/domain/entities/job_detail.dart';
import 'package:uptimex/domain/entities/job_status.dart';
import 'package:uptimex/domain/job_lifecycle.dart';
import 'package:uptimex/features/technician/job_details/application/job_action_controller.dart';
import 'package:uptimex/features/technician/job_details/presentation/work_timer.dart';
import 'package:uptimex/features/technician/jobs/application/jobs_providers.dart';

import '../helpers/fake_jobs_repository.dart';
import '../helpers/helpers.dart';

JobDetail realDetail() => JobDetailDto.fromBody(loadFixture('real/job_detail.json'))!.toEntity();

JobDetail withTimeline(JobStatus status, List<(String, DateTime)> events, {DateTime? startedAt, DateTime? pausedAt}) {
  final base = realDetail();
  return base.copyWith(
    job: base.job.copyWith(status: status),
    startedAt: startedAt,
    pausedAt: pausedAt,
    timeline: [for (final (s, at) in events) TimelineEvent(status: s, at: at)],
  );
}

DateTime t(int h, [int m = 0]) => DateTime(2026, 11, 12, h, m);

void main() {
  group('WorkClock (from the timeline)', () {
    test('REAL in-progress job: running since its in_progress event', () {
      final d = realDetail();
      final clock = WorkClock.from(d);
      expect(clock.isRunning, isTrue);
      expect(clock.runningSince!.isAtSameMomentAs(DateTime.parse('2026-11-03T16:18:42+03:00')), isTrue);
      final now = clock.runningSince!.add(const Duration(minutes: 90));
      expect(clock.workAt(now), const Duration(minutes: 90));
    });

    test('adds up work between pauses; pause time counted separately', () {
      final d = withTimeline(JobStatus.inProgress, [
        ('dispatched', t(8)),
        ('in_progress', t(9)),
        ('paused', t(10)),
        ('in_progress', t(10, 30)),
      ]);
      final clock = WorkClock.from(d);
      expect(clock.workAt(t(11)), const Duration(minutes: 90));
      expect(clock.pausedAt(t(11)), const Duration(minutes: 30));
    });

    test('paused job: timer stopped at the pause', () {
      final d = withTimeline(JobStatus.paused, [('in_progress', t(9)), ('paused', t(9, 45))]);
      final clock = WorkClock.from(d);
      expect(clock.isRunning, isFalse);
      expect(clock.workAt(t(15)), const Duration(minutes: 45));
      expect(clock.pausedSince, t(9, 45));
    });

    test('paused job with no pause event: closes at paused_at', () {
      final d = withTimeline(JobStatus.paused, [('in_progress', t(9))], pausedAt: t(9, 20));
      expect(WorkClock.from(d).workedClosed, const Duration(minutes: 20));
    });

    test('no timeline: falls back to started_at', () {
      final d = withTimeline(JobStatus.inProgress, [], startedAt: t(8));
      expect(WorkClock.from(d).workAt(t(8, 5)), const Duration(minutes: 5));
    });

    test('assigned job has no time; clock skew never goes negative', () {
      expect(WorkClock.from(withTimeline(JobStatus.dispatched, [('dispatched', t(8))])).hasAny, isFalse);
      final skew = WorkClock.from(withTimeline(JobStatus.inProgress, [('in_progress', t(12))]));
      expect(skew.workAt(t(11)), Duration.zero);
    });

    test('formatClock', () {
      expect(formatClock(const Duration(minutes: 7, seconds: 5)), '0:07:05');
      expect(formatClock(const Duration(hours: 26, minutes: 1)), '26:01:00');
    });
  });

  group('checkStart', () {
    const now = '2026-11-12T09:00:00';
    Job job(String id, JobStatus s, {DateTime? date}) => Job(id: id, status: s, number: 'J-$id', scheduledDate: date);

    test('blocks when another job is in progress (not this one)', () {
      final me = job('1', JobStatus.dispatched, date: DateTime(2026, 11, 12));
      final check = checkStart(me, [me, job('2', JobStatus.inProgress)], DateTime.parse(now));
      expect(check.isBlocked, isTrue);
      expect(check.otherInProgress?.id, '2');
      // The job itself being in progress doesn't count.
      final self = job('2', JobStatus.inProgress);
      expect(checkStart(self, [self], DateTime.parse(now)).isBlocked, isFalse);
    });

    test('warns when scheduled for another day; not for today or unscheduled', () {
      final n = DateTime.parse(now);
      expect(checkStart(job('1', JobStatus.dispatched, date: DateTime(2026, 11, 13)), [], n).otherDay, isNotNull);
      expect(checkStart(job('1', JobStatus.dispatched, date: DateTime(2026, 11, 3)), [], n).otherDay, isNotNull);
      expect(checkStart(job('1', JobStatus.dispatched, date: DateTime(2026, 11, 12)), [], n).otherDay, isNull);
      expect(checkStart(job('1', JobStatus.dispatched), [], n).otherDay, isNull);
      // Resume doesn't check the day.
      final late = job('1', JobStatus.paused, date: DateTime(2026, 11, 3));
      expect(checkStart(late, [], n, checkDay: false).otherDay, isNull);
    });
  });

  group('JobsApi lifecycle (REAL error responses)', () {
    JobsRepositoryImpl repo(FakeAdapter adapter) => JobsRepositoryImpl(
      JobsApi(
        createDio(config: testConfig, tokenStorage: InMemoryTokenStorage('t'), onUnauthorized: () {}, adapter: adapter),
      ),
    );

    test('start/pause/resume POST to the right paths; pause sends the reason', () async {
      final adapter = FakeAdapter((_) => (status: 200, body: {'message': 'ok'}));
      final r = repo(adapter);
      expect((await r.start('7')).isOk, isTrue);
      expect((await r.pause('7', reason: 'Waiting for parts')).isOk, isTrue);
      expect((await r.resume('7')).isOk, isTrue);
      expect(adapter.requests.map((o) => '${o.method} ${o.path}'), [
        'POST /jobs/7/start',
        'POST /jobs/7/pause',
        'POST /jobs/7/resume',
      ]);
      final body = adapter.requests[1].data;
      expect(body is String ? jsonDecode(body) : body, {'reason': 'Waiting for parts'});
    });

    test('409 wrong state -> ConflictFailure with the server message', () async {
      final adapter = FakeAdapter((_) => (status: 409, body: loadFixture('real/lifecycle_start_409_wrong_state.json')));
      final f = (await repo(adapter).start('7')).failureOrNull;
      expect(f, isA<ConflictFailure>());
      expect(f!.serverMessage, "Can't start the job: the job is In Progress.");
    });

    test('422 missing reason -> ValidationFailure on `reason`', () async {
      final adapter = FakeAdapter((_) => (status: 422, body: loadFixture('real/lifecycle_pause_422_no_reason.json')));
      final f = (await repo(adapter).pause('7', reason: '')).failureOrNull;
      expect((f! as ValidationFailure).firstErrorFor('reason'), 'The reason field is required.');
    });

    test('a 503 on a write is NOT retried (not idempotent)', () async {
      final adapter = FakeAdapter((_) => (status: 503, body: {'message': 'down'}));
      final f = (await repo(adapter).start('7')).failureOrNull;
      expect(f, isA<ServerFailure>());
      expect(adapter.requests, hasLength(1));
    });
  });

  group('JobActionController (through the sync queue)', () {
    ProviderContainer containerWith(FakeJobsRepository fake) {
      final c = ProviderContainer(
        retry: (_, _) => null,
        overrides: [jobsRepositoryProvider.overrideWithValue(fake), ...offlineOverrides()],
      );
      addTearDown(c.dispose);
      return c;
    }

    test('online: sends the action, then re-fetches the job', () async {
      final fake = FakeJobsRepository();
      final container = containerWith(fake);
      final sub = container.listen(jobDetailProvider('7'), (_, _) {});
      addTearDown(sub.close);
      await container.read(jobDetailBaseProvider('7').future);
      fake.calls.clear();

      final outcome = await container.read(jobActionProvider('7').notifier).run(JobAction.pause, reason: 'Break');
      expect(outcome, isA<Sent>());
      expect(container.read(jobActionProvider('7')), isNull);
      final after = await container.read(jobDetailBaseProvider('7').future);
      expect(after.job.status, JobStatus.paused);
      expect(fake.calls, containsAllInOrder(['pause:7:Break', 'job:7']));
    });

    test('no signal: queued on the phone, and the job shows it at once', () async {
      final fake = FakeJobsRepository()..actionResults['pause'] = const Err(NetworkFailure(NetworkIssue.timeout));
      final container = containerWith(fake);
      final sub = container.listen(jobDetailProvider('7'), (_, _) {});
      addTearDown(sub.close);
      await container.read(jobDetailBaseProvider('7').future);
      final paused = await container.read(jobActionProvider('7').notifier).run(JobAction.pause, reason: 'Break');
      expect(paused, isA<Queued>());
      await Future<void>.delayed(Duration.zero);
      // Overlay: the server still says in progress, the technician sees paused.
      expect(container.read(jobDetailProvider('7')).value!.job.status, JobStatus.paused);
      expect(container.read(jobDetailProvider('7')).value!.pauseReason, 'Break');
    });
  });
}
