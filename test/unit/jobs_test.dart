import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uptimex/core/config/app_config.dart';
import 'package:uptimex/core/errors/failure.dart';
import 'package:uptimex/core/errors/result.dart';
import 'package:uptimex/core/network/dio_client.dart';
import 'package:uptimex/core/storage/token_storage.dart';
import 'package:uptimex/core/utils/launchers.dart';
import 'package:uptimex/data/api/jobs_api.dart';
import 'package:uptimex/data/repositories/jobs_repository_impl.dart';
import 'package:uptimex/domain/entities/job.dart';
import 'package:uptimex/domain/entities/job_priority.dart';
import 'package:uptimex/domain/entities/job_status.dart';
import 'package:uptimex/domain/repositories/jobs_repository.dart';
import 'package:uptimex/domain/today_plan.dart';
import 'package:uptimex/features/technician/jobs/application/jobs_providers.dart';

import '../helpers/fake_jobs_repository.dart';
import '../helpers/helpers.dart';

Job job(
  String id,
  JobStatus status, {
  DateTime? date,
  String? time,
  JobPriority priority = JobPriority.normal,
}) => Job(id: id, number: 'FSJ-$id', status: status, scheduledDate: date, scheduledTime: time, priority: priority);

void main() {
  final now = DateTime(2026, 11, 12, 10);

  group('TodayPlan', () {
    test('hero is the in-progress job; then paused; then assigned by time', () {
      final plan = TodayPlan.from([
        job('a', JobStatus.dispatched, date: DateTime(2026, 11, 12), time: '14:00'),
        job('b', JobStatus.paused, date: DateTime(2026, 11, 10)),
        job('c', JobStatus.dispatched, date: DateTime(2026, 11, 12), time: '09:00'),
        job('d', JobStatus.inProgress, date: DateTime(2026, 11, 12)),
        job('e', JobStatus.dispatched), // unscheduled goes last
      ]);
      expect(plan.hero?.id, 'd');
      expect(plan.upcoming.map((j) => j.id), ['b', 'c', 'a', 'e']);
    });

    test('without active work, the next scheduled job is the hero', () {
      final plan = TodayPlan.from([
        job('late', JobStatus.dispatched, date: DateTime(2026, 11, 13)),
        job('soon', JobStatus.dispatched, date: DateTime(2026, 11, 12), time: '08:00'),
      ]);
      expect(plan.hero?.id, 'soon');
    });

    test('read-only jobs are excluded; empty list -> no hero', () {
      expect(TodayPlan.from([job('x', JobStatus.completed), job('y', JobStatus.cancelled)]).isEmpty, isTrue);
      expect(TodayPlan.from(const []).isEmpty, isTrue);
    });

    test('REAL active list: two in-progress (earliest first), paused next', () {
      final page = realActivePage();
      final plan = TodayPlan.from(page.items);
      expect(plan.hero?.number, 'FSJ-202611-0002');
      expect(plan.upcoming.map((j) => j.number), ['FSJ-202611-0004', 'FSJ-202611-0007']);
    });
  });

  test('scheduleDay', () {
    expect(scheduleDay(job('1', JobStatus.dispatched, date: DateTime(2026, 11, 11)), now), ScheduleDay.overdue);
    expect(scheduleDay(job('2', JobStatus.inProgress, date: DateTime(2026, 11, 3)), now), ScheduleDay.past);
    expect(scheduleDay(job('3', JobStatus.dispatched, date: DateTime(2026, 11, 12)), now), ScheduleDay.today);
    expect(scheduleDay(job('4', JobStatus.dispatched, date: DateTime(2026, 11, 13)), now), ScheduleDay.tomorrow);
    expect(scheduleDay(job('5', JobStatus.dispatched, date: DateTime(2026, 11, 20)), now), ScheduleDay.later);
    expect(scheduleDay(job('6', JobStatus.dispatched), now), ScheduleDay.unscheduled);
  });

  group('launchers', () {
    test('maps: maps_url, then coordinates, then address search', () {
      expect(buildMapsUri(mapsUrl: 'https://maps.app.goo.gl/x')?.host, 'maps.app.goo.gl');
      expect(buildMapsUri(latitude: -1.3, longitude: 36.8)?.queryParameters['query'], '-1.3,36.8');
      expect(buildMapsUri(query: 'Mombasa Rd, Nairobi')?.queryParameters['query'], 'Mombasa Rd, Nairobi');
      expect(buildMapsUri(mapsUrl: 'javascript:alert(1)'), isNull);
      expect(buildMapsUri(mapsUrl: 'https://www.google.co.ke/maps/place/x')?.host, 'www.google.co.ke');
      expect(buildMapsUri(mapsUrl: 'geo:-1.3,36.8')?.scheme, 'geo');
      // Not a map link: another site, plain http, or a look-alike host.
      expect(buildMapsUri(mapsUrl: 'https://evil.example/maps'), isNull);
      expect(buildMapsUri(mapsUrl: 'http://maps.google.com/?q=x'), isNull);
      expect(buildMapsUri(mapsUrl: 'https://maps.google.com.evil.example/'), isNull);
      // ...but coordinates still give a working link.
      expect(buildMapsUri(mapsUrl: 'https://evil.example', latitude: 1, longitude: 2)?.host, 'www.google.com');
      expect(buildMapsUri(), isNull);
    });

    test('tel: cleans punctuation, rejects junk', () {
      expect(buildTelUri('+254 700 450-538').toString(), 'tel:+254700450538');
      expect(buildTelUri('0712 345 678').toString(), 'tel:0712345678');
      expect(buildTelUri('<redacted:phone>'), isNull);
      expect(buildTelUri(''), isNull);
      expect(buildTelUri(null), isNull);
    });
  });

  group('JobsApi over HTTP (fake adapter)', () {
    JobsRepositoryImpl repo(FakeAdapter adapter) => JobsRepositoryImpl(
      JobsApi(
        createDio(config: testConfig, tokenStorage: InMemoryTokenStorage('t'), onUnauthorized: () {}, adapter: adapter),
      ),
    );

    test('sends filter and page; parses the REAL list', () async {
      final adapter = FakeAdapter((_) => (status: 200, body: loadFixture('real/jobs_active.json')));
      final r = repo(adapter);
      final page = (await r.jobs(JobFilter.active)).valueOrNull!;
      expect(page.items, hasLength(3));
      expect(adapter.requests.last.uri.queryParameters, {'filter': 'active'});
      await r.jobs(JobFilter.history, page: 2);
      expect(adapter.requests.last.uri.queryParameters, {'filter': 'history', 'page': '2'});
    });

    test('REAL detail -> entity', () async {
      final adapter = FakeAdapter((_) => (status: 200, body: loadFixture('real/job_detail.json')));
      final d = (await repo(adapter).job('7')).valueOrNull!;
      expect(adapter.requests.single.uri.path, '/v1/jobs/7');
      expect(d.job.number, 'FSJ-202611-0002');
      expect(d.requiresSignature, isTrue);
      expect(d.site.town, 'Nairobi');
      expect(d.equipment?.productLine, 'Ingersoll Rand');
      expect(d.timeline, hasLength(4));
      expect(d.actions.canPause, isTrue);
      expect(d.partsCount, 0);
    });

    test('REAL 404 -> ServerFailure(404)', () async {
      final adapter = FakeAdapter((_) => (status: 404, body: loadFixture('real/job_not_found_404.json')));
      final f = (await repo(adapter).job('999')).failureOrNull;
      expect(f, isA<ServerFailure>());
      expect((f! as ServerFailure).isNotFound, isTrue);
    });

    test('REAL summary', () async {
      final adapter = FakeAdapter((_) => (status: 200, body: loadFixture('real/summary.json')));
      final s = (await repo(adapter).summary()).valueOrNull!;
      expect(s.inProgress, 2);
    });
  });

  group('JobsListController pagination', () {
    Paged<Job> pageOf(List<String> ids, int current, int last) =>
        Paged(items: [for (final id in ids) job(id, JobStatus.completed)], currentPage: current, lastPage: last);

    ProviderContainer make(FakeJobsRepository fake) {
      final c = ProviderContainer(
        retry: (_, _) => null,
        overrides: [
          appConfigProvider.overrideWithValue(testConfig),
          jobsRepositoryProvider.overrideWithValue(fake),
        ],
      );
      addTearDown(c.dispose);
      c.listen(jobsListProvider(JobFilter.history), (_, _) {});
      return c;
    }

    test('loads more, dedupes, stops at last page', () async {
      final fake = FakeJobsRepository(
        pages: {
          JobFilter.history: [
            Ok(pageOf(['1', '2'], 1, 2)),
            Ok(pageOf(['2', '3'], 2, 2)),
          ],
        },
      );
      final c = make(fake);
      final first = await c.read(jobsListProvider(JobFilter.history).future);
      expect(first.hasMore, isTrue);
      await c.read(jobsListProvider(JobFilter.history).notifier).loadMore();
      final s = c.read(jobsListProvider(JobFilter.history)).value!;
      expect(s.items.map((j) => j.id), ['1', '2', '3']);
      expect(s.hasMore, isFalse);
      await c.read(jobsListProvider(JobFilter.history).notifier).loadMore();
      expect(fake.calls.where((x) => x.startsWith('jobs')), ['jobs:history:1', 'jobs:history:2']);
    });

    test('a failed next page keeps the items and records the error', () async {
      final fake = FakeJobsRepository(
        pages: {
          JobFilter.history: [
            Ok(pageOf(['1'], 1, 2)),
            const Err(NetworkFailure(NetworkIssue.noConnection)),
          ],
        },
      );
      final c = make(fake);
      await c.read(jobsListProvider(JobFilter.history).future);
      await c.read(jobsListProvider(JobFilter.history).notifier).loadMore();
      final s = c.read(jobsListProvider(JobFilter.history)).value!;
      expect(s.items, hasLength(1));
      expect(s.loadMoreError, isA<NetworkFailure>());
      expect(s.loadingMore, isFalse);
    });
  });
}

Paged<Job> realActivePage() => FakeJobsRepository().pages[JobFilter.active]!.first.valueOrNull!;
