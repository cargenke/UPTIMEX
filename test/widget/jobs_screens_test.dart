import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:mocktail/mocktail.dart';
import 'package:uptimex/core/errors/failure.dart';
import 'package:uptimex/core/errors/result.dart';
import 'package:uptimex/core/utils/clock.dart';
import 'package:uptimex/data/dto/job_detail_dto.dart';
import 'package:uptimex/data/repositories/auth_repository_impl.dart';
import 'package:uptimex/data/repositories/jobs_repository_impl.dart';
import 'package:uptimex/domain/entities/job.dart';
import 'package:uptimex/domain/entities/job_detail.dart';
import 'package:uptimex/domain/entities/job_status.dart';
import 'package:uptimex/domain/repositories/auth_repository.dart';
import 'package:uptimex/domain/repositories/jobs_repository.dart';
import 'package:uptimex/features/technician/home_today/presentation/today_screen.dart';
import 'package:uptimex/features/technician/job_details/presentation/job_detail_screen.dart';
import 'package:uptimex/features/technician/jobs/application/jobs_providers.dart';
import 'package:uptimex/features/technician/jobs/presentation/jobs_screen.dart';

import '../helpers/fake_jobs_repository.dart';
import '../helpers/helpers.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository auth;
  late FakeJobsRepository jobs;

  setUp(() {
    auth = MockAuthRepository();
    when(() => auth.hasToken()).thenAnswer((_) async => false);
    jobs = FakeJobsRepository();
  });

  Future<void> pump(WidgetTester tester, Widget screen) async {
    await pumpScreen(
      tester,
      screen,
      overrides: [
        authRepositoryProvider.overrideWithValue(auth),
        jobsRepositoryProvider.overrideWithValue(jobs),
        clockProvider.overrideWithValue(() => DateTime(2026, 11, 12, 9, 30)),
      ],
    );
    // Let the fake repository futures complete (avoid pumpAndSettle: skeletons pulse forever).
    for (var i = 0; i < 5; i++) {
      await tester.pump();
    }
  }

  group('Today', () {
    testWidgets('REAL data: summary tiles, hero job and route timeline', (tester) async {
      final semantics = tester.ensureSemantics();
      await pump(tester, const TodayScreen());
      expect(find.text('Good morning'), findsOneWidget);
      expect(find.text('Thursday 12 November'), findsOneWidget);
      // Summary from /summary (to_do 0, in_progress 2, paused 1).
      expect(find.bySemanticsLabel('In progress: 2'), findsOneWidget);
      expect(find.bySemanticsLabel('Paused: 1'), findsOneWidget);
      expect(find.text('2 jobs completed this month'), findsOneWidget);
      // Hero = earliest in-progress job with ONE primary action.
      final hero = find.byKey(const Key('today.hero'));
      expect(find.descendant(of: hero, matching: find.text('FSJ-202611-0002')), findsOneWidget);
      expect(find.descendant(of: hero, matching: find.text('Current job')), findsOneWidget);
      // In progress -> the one primary action is Complete.
      expect(
        find.descendant(of: find.byKey(const Key('today.hero.primary')), matching: find.text('Complete job')),
        findsOneWidget,
      );
      // The others on the timeline, in route order.
      await tester.scrollUntilVisible(find.byKey(const ValueKey('today.timeline.12')), 200);
      expect(find.byKey(const ValueKey('today.timeline.9')), findsOneWidget);
      expect(find.byKey(const ValueKey('today.timeline.12')), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('paused hero -> Resume job sends resume and confirms', (tester) async {
      final paused = realActivePage().items.where((j) => j.status == JobStatus.paused).toList();
      jobs.pages[JobFilter.active] = [Ok(Paged<Job>(items: paused))];
      await pump(tester, const TodayScreen());
      final primary = find.byKey(const Key('today.hero.primary'));
      expect(find.descendant(of: primary, matching: find.text('Resume job')), findsOneWidget);
      await tester.tap(primary);
      await settle(tester);
      expect(jobs.calls, contains('resume:${paused.single.id}'));
      expect(find.text('Job resumed. The work timer is running.'), findsOneWidget);
    });

    testWidgets('no active jobs -> empty state, no hero', (tester) async {
      jobs.pages[JobFilter.active] = [const Ok(Paged<Job>(items: <Job>[]))];
      await pump(tester, const TodayScreen());
      expect(find.text('No jobs assigned'), findsOneWidget);
      expect(find.byKey(const Key('today.hero')), findsNothing);
    });

    testWidgets('offline -> neutral banner with retry; retry reloads', (tester) async {
      jobs.pages[JobFilter.active] = [const Err(NetworkFailure(NetworkIssue.noConnection))];
      await pump(tester, const TodayScreen());
      expect(find.byIcon(LucideIcons.wifiOff), findsOneWidget);
      expect(find.text('No connection. Check your signal and try again.'), findsOneWidget);

      jobs.pages[JobFilter.active] = [Ok(realActivePage())];
      await tester.tap(find.text('Retry'));
      for (var i = 0; i < 5; i++) {
        await tester.pump();
      }
      expect(find.byKey(const Key('today.hero')), findsOneWidget);
    });
  });

  testWidgets('Jobs: Active tab lists REAL jobs; History tab switches', (tester) async {
    await pump(tester, const JobsScreen());
    expect(find.byKey(const ValueKey('jobs.7')), findsOneWidget);
    expect(find.text('FSJ-202611-0002'), findsOneWidget);
    await tester.tap(find.text('History'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('jobs.10')), findsOneWidget);
    expect(jobs.calls, containsAll(['jobs:active:1', 'jobs:history:1']));
  });

  group('Job detail', () {
    testWidgets('REAL job: stepper, sections, activity; no Call without a real phone', (tester) async {
      final semantics = tester.ensureSemantics();
      await pump(tester, const JobDetailScreen(jobId: '7'));
      expect(find.text('FSJ-202611-0002'), findsOneWidget); // app bar
      expect(find.bySemanticsLabel(RegExp('Working, step 2 of 3')), findsOneWidget);
      expect(find.text('Customer and site'), findsOneWidget);
      expect(find.text('Nairobi'), findsWidgets);
      // The fixture's phone is redacted, so there's no valid number and no Call button.
      expect(find.text('Call customer'), findsNothing);
      expect(find.text('Navigate'), findsOneWidget);
      // In progress: Pause beside Complete, and the live work timer.
      expect(find.byKey(const Key('detail.action.pause')), findsOneWidget);
      expect(find.byKey(const Key('detail.action.complete')), findsOneWidget);
      expect(find.byKey(const Key('detail.action.start')), findsNothing);
      expect(find.byKey(const Key('detail.workTimer')), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp(r'^Work time: .*, Running$')), findsOneWidget);
      const signatureNote = 'A customer signature is needed to complete this job.';
      await tester.scrollUntilVisible(find.text(signatureNote), 300, scrollable: _mainList);
      expect(find.text(signatureNote), findsOneWidget);
      await tester.scrollUntilVisible(find.text('Activity'), 300, scrollable: _mainList);
      expect(find.text('Dispatched'), findsWidgets);
      semantics.dispose();
    });

    testWidgets('paused job shows banner 7 with the reason and Resume', (tester) async {
      final base = JobDetailDto.fromBody(loadFixture('real/job_detail.json'))!.toEntity();
      jobs.details['7'] = Ok(
        base.copyWith(
          job: base.job.copyWith(status: JobStatus.paused, statusLabel: 'Paused'),
          pauseReason: 'Waiting for parts',
          pausedAt: DateTime(2026, 11, 12, 8, 15),
          customer: base.customer.copyWith(phone: '+254 700 000 000'),
          actions: const JobActions(canResume: true),
        ),
      );
      await pump(tester, const JobDetailScreen(jobId: '7'));
      final banner = find.byKey(const Key('detail.pausedBanner'));
      expect(find.descendant(of: banner, matching: find.text('Paused: Waiting for parts')), findsOneWidget);
      expect(find.descendant(of: banner, matching: find.byIcon(LucideIcons.pause)), findsOneWidget);
      expect(find.descendant(of: banner, matching: find.textContaining('Timer stopped at')), findsOneWidget);
      expect(find.text('Call customer'), findsOneWidget);
      expect(find.byKey(const Key('detail.action.pause')), findsNothing);

      // Resume from the banner; the job is re-fetched and runs again.
      await tester.tap(find.descendant(of: banner, matching: find.text('Resume job')));
      await settle(tester);
      expect(jobs.calls, containsAllInOrder(['resume:7', 'job:7']));
      expect(find.byKey(const Key('detail.pausedBanner')), findsNothing);
      expect(find.byKey(const Key('detail.action.pause')), findsOneWidget);
    });

    testWidgets('AMC job: billing banner with coverage; what is missing before Complete', (tester) async {
      final base = JobDetailDto.fromBody(loadFixture('real/job_detail.json'))!.toEntity();
      jobs.details['7'] = Ok(
        base.copyWith(
          billing: BillingInfo(
            basis: BillingBasis.amc,
            label: 'Covered by AMC (AMC-2026-014, until 11 Nov 2027)',
            unitOnAmc: true,
            contract: AmcContract(
              number: 'AMC-2026-014',
              endDate: DateTime(2027, 11, 11),
              coverage: const ['Labour', 'Filters: every 250 hours'],
            ),
          ),
          actions: base.actions.copyWith(
            missingToComplete: const {
              'sub_job_id': 'Choose the sub job.',
              'work_location': 'Enter where the work was done.',
            },
          ),
        ),
      );
      await pump(tester, const JobDetailScreen(jobId: '7'));
      final amc = find.byKey(const Key('detail.billing.amc'));
      expect(find.descendant(of: amc, matching: find.text('Covered by AMC')), findsOneWidget);
      expect(
        find.descendant(of: amc, matching: find.text('Covered by AMC (AMC-2026-014, until 11 Nov 2027)')),
        findsOneWidget,
      );
      final missing = find.byKey(const Key('detail.missingToComplete'));
      expect(
        find.descendant(of: missing, matching: find.text('Choose the sub job.\nEnter where the work was done.')),
        findsOneWidget,
      );

      await tester.tap(find.descendant(of: amc, matching: find.text('What’s covered')));
      await settle(tester);
      expect(find.byKey(const Key('detail.billing.coverage')), findsOneWidget);
      expect(find.text('Filters: every 250 hours'), findsOneWidget);
    });

    testWidgets('paid job: plain billing banner; invoiced job is read-only with its label', (tester) async {
      final base = JobDetailDto.fromBody(loadFixture('real/job_detail.json'))!.toEntity();
      jobs.details['7'] = Ok(
        base.copyWith(
          job: base.job.copyWith(status: JobStatus.invoiced, statusLabel: 'Invoiced'),
          billing: const BillingInfo(basis: BillingBasis.paid, label: 'Paid service'),
          actions: const JobActions(missingToComplete: {'work_location': 'Enter where the work was done.'}),
        ),
      );
      await pump(tester, const JobDetailScreen(jobId: '7'));
      expect(find.byKey(const Key('detail.billing.paid')), findsOneWidget);
      expect(find.text('Paid service'), findsOneWidget);
      expect(find.text('Invoiced'), findsWidgets); // chip and read-only banner
      // Not active: nothing to complete, so no "still needed" list and no actions.
      expect(find.byKey(const Key('detail.missingToComplete')), findsNothing);
      expect(find.byKey(const Key('detail.action.complete')), findsNothing);
    });

    testWidgets('Pause asks for a reason, sends it, and shows the paused state', (tester) async {
      await pump(tester, const JobDetailScreen(jobId: '7'));
      await tester.tap(find.byKey(const Key('detail.action.pause')));
      await settle(tester);
      expect(find.text('Why are you pausing?'), findsOneWidget);

      await tester.tap(find.byKey(const Key('pause.submit')));
      await settle(tester);
      expect(find.text('Enter a reason to pause.'), findsOneWidget);
      expect(jobs.calls.where((c) => c.startsWith('pause')), isEmpty);

      await tester.tap(find.widgetWithText(ChoiceChip, 'Waiting for parts'));
      await tester.pump();
      await tester.tap(find.byKey(const Key('pause.submit')));
      await settle(tester);
      expect(jobs.calls, containsAllInOrder(['pause:7:Waiting for parts', 'job:7']));
      expect(find.text('Job paused. The work timer has stopped.'), findsOneWidget);
      final banner = find.byKey(const Key('detail.pausedBanner'));
      expect(find.descendant(of: banner, matching: find.text('Paused: Waiting for parts')), findsOneWidget);
      expect(find.byKey(const Key('detail.action.resume')), findsOneWidget);
    });

    testWidgets('Start is blocked while another job is in progress', (tester) async {
      jobs.details['20'] = Ok(_assignedJob(DateTime(2026, 11, 12)));
      await pump(tester, const JobDetailScreen(jobId: '20'));
      // The REAL active list has jobs in progress. Load it as the Today tab would.
      ProviderScope.containerOf(tester.element(find.byType(JobDetailScreen))).read(jobsListProvider(JobFilter.active));
      await settle(tester);

      await tester.tap(find.byKey(const Key('detail.action.start')));
      await settle(tester);
      expect(find.byKey(const Key('lifecycle.otherInProgress')), findsOneWidget);
      expect(find.textContaining('FSJ-202611-0002 is in progress'), findsOneWidget);
      await tester.tap(find.text('Close'));
      await settle(tester);
      expect(jobs.calls.where((c) => c.startsWith('start')), isEmpty);
    });

    testWidgets('Start warns when the job is scheduled for another day', (tester) async {
      jobs
        ..pages[JobFilter.active] = [const Ok(Paged<Job>(items: <Job>[]))]
        ..details['20'] = Ok(_assignedJob(DateTime(2026, 11, 13)));
      await pump(tester, const JobDetailScreen(jobId: '20'));
      await tester.tap(find.byKey(const Key('detail.action.start')));
      await settle(tester);
      expect(find.text('This job is scheduled for Friday 13 November. Start it anyway?'), findsOneWidget);
      await tester.tap(find.text('Start anyway'));
      await settle(tester);
      expect(jobs.calls, containsAllInOrder(['start:20', 'job:20']));
      expect(find.text('Job started. The work timer is running.'), findsOneWidget);
      expect(find.byKey(const Key('detail.action.pause')), findsOneWidget);
    });

    testWidgets('a 409 from the server shows its message and refreshes the job', (tester) async {
      final message = loadFixture('real/lifecycle_start_409_wrong_state.json')['message'] as String;
      jobs
        ..pages[JobFilter.active] = [const Ok(Paged<Job>(items: <Job>[]))]
        ..details['20'] = Ok(_assignedJob(DateTime(2026, 11, 12)))
        ..actionResults['start'] = Err(ConflictFailure(serverMessage: message));
      await pump(tester, const JobDetailScreen(jobId: '20'));
      await tester.tap(find.byKey(const Key('detail.action.start')));
      await settle(tester);
      expect(find.text(message), findsOneWidget);
      expect(jobs.calls, containsAllInOrder(['start:20', 'job:20']));
    });

    testWidgets('unknown job -> error banner with retry', (tester) async {
      await pump(tester, const JobDetailScreen(jobId: '404'));
      expect(find.text('This item no longer exists.'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
    });
  });
}

/// Pumps through dialog, sheet and snackbar animations. Not pumpAndSettle: the
/// work timer ticks every second, so the tree never settles.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// The REAL job, re-shaped as a new assigned job (id 20) that can be started.
JobDetail _assignedJob(DateTime scheduled) {
  final base = JobDetailDto.fromBody(loadFixture('real/job_detail.json'))!.toEntity();
  return base.copyWith(
    job: base.job.copyWith(id: '20', number: 'FSJ-TEST-0020', status: JobStatus.dispatched, scheduledDate: scheduled),
    startedAt: null,
    arrivedAt: null,
    timeline: const [],
    actions: const JobActions(canStart: true),
  );
}

/// The screen's main list. SelectableText adds its own Scrollables, so the test names this one.
final Finder _mainList = find.descendant(of: find.byType(ListView), matching: find.byType(Scrollable)).first;

Paged<Job> realActivePage() => FakeJobsRepository().pages[JobFilter.active]!.first.valueOrNull!;
