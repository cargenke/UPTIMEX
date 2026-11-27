import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:uptimex/core/errors/failure.dart';
import 'package:uptimex/core/errors/result.dart';
import 'package:uptimex/core/utils/clock.dart';
import 'package:uptimex/data/dto/job_detail_dto.dart';
import 'package:uptimex/data/repositories/auth_repository_impl.dart';
import 'package:uptimex/data/repositories/jobs_repository_impl.dart';
import 'package:uptimex/domain/entities/job_detail.dart';
import 'package:uptimex/domain/entities/report.dart';
import 'package:uptimex/domain/repositories/auth_repository.dart';
import 'package:uptimex/features/technician/report/application/completion_controller.dart';
import 'package:uptimex/features/technician/report/presentation/completion_wizard_screen.dart';
import 'package:uptimex/features/technician/signature/application/signature_draft.dart';

import '../helpers/fake_jobs_repository.dart';
import '../helpers/helpers.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

JobDetail realDetail() => JobDetailDto.fromBody(loadFixture('real/job_detail.json'))!.toEntity();

const kSuggestion = 'Mlolongo quarry, gate 2';

/// The REAL job as the November 2026 API sends it: sub jobs required, and the
/// site as the suggested work location. With one option it is preselected.
JobDetail withWork(
  JobDetail d, {
  List<SubJobOption> options = const [SubJobOption(id: '4', name: 'Hose replacement')],
  String? suggestion = kSuggestion,
}) => d.copyWith(subJobOptions: options, subJobRequired: true, workLocationSuggestion: suggestion);

class _Host extends StatelessWidget {
  const _Host();

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: TextButton(
        onPressed: () => Navigator.of(
          context,
        ).push(MaterialPageRoute<void>(builder: (_) => const CompletionWizardScreen(jobId: '7'))),
        child: const Text('open'),
      ),
    ),
  );
}

Future<void> settle(WidgetTester tester, [int frames = 8]) async {
  for (var i = 0; i < frames; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  late FakeJobsRepository jobs;
  late MockAuthRepository auth;

  setUp(() {
    auth = MockAuthRepository();
    when(() => auth.hasToken()).thenAnswer((_) async => false);
    jobs = FakeJobsRepository();
    jobs.details['7'] = Ok(withWork(realDetail()));
  });

  Future<void> open(WidgetTester tester) async {
    await pumpScreen(
      tester,
      const _Host(),
      overrides: [
        authRepositoryProvider.overrideWithValue(auth),
        jobsRepositoryProvider.overrideWithValue(jobs),
        clockProvider.overrideWithValue(() => DateTime(2026, 11, 12, 9, 30)),
        reportAutosaveDelayProvider.overrideWithValue(const Duration(milliseconds: 300)),
      ],
    );
    await tester.tap(find.text('open'));
    await settle(tester);
  }

  ProviderContainer container(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(_Host, skipOffstage: false)));

  String counter(WidgetTester tester) => tester.widget<Text>(find.byKey(const Key('complete.stepCounter'))).data!;

  Future<void> next(WidgetTester tester) async {
    await tester.tap(find.byKey(const Key('complete.next')));
    await settle(tester, 3);
  }

  final body = find.descendant(of: find.byKey(const Key('complete.body')), matching: find.byType(Scrollable)).first;

  testWidgets('REAL job (no form): 6 steps; sub job and notes autosave; signature required; submit', (tester) async {
    jobs.details['7'] = Ok(
      withWork(
        realDetail(),
        options: const [
          SubJobOption(id: '4', name: 'Hose replacement'),
          SubJobOption(id: '5', name: 'Service'),
        ],
      ),
    );
    await open(tester);
    expect(counter(tester), 'Step 1 of 6 · Work done');
    // Location prefilled from the site; nothing chosen yet with two sub jobs.
    expect(find.text(kSuggestion), findsOneWidget);
    expect(find.text('Filled in from the job site. Change it if you worked somewhere else.'), findsOneWidget);
    await tester.tap(find.byKey(const Key('complete.sub_job_id')));
    await settle(tester, 3);
    await tester.tap(find.text('Service').last);
    await settle(tester, 5);
    expect(jobs.savedReports.last.subJobId, '5');
    expect(jobs.savedReports.last.workLocation, kSuggestion);

    await next(tester);
    expect(counter(tester), 'Step 2 of 6 · Parts');
    expect(find.text('Parts are added to the job straight away.'), findsOneWidget);
    await next(tester);
    expect(counter(tester), 'Step 3 of 6 · Photos');
    await next(tester);
    expect(counter(tester), 'Step 4 of 6 · Notes and time');

    // The REAL job has run since 3 Nov (> a week), so work time isn't pre-filled.
    expect(find.text('Work and break time come from the job timer. Change them if needed.'), findsNothing);
    await tester.enterText(find.byKey(const Key('complete.technician_notes')), 'Replaced the drive belt.');
    await tester.enterText(find.byKey(const Key('complete.work_minutes')), '90');
    await tester.enterText(find.byKey(const Key('complete.travel_minutes')), '-5'); // minus is filtered out
    await tester.enterText(find.byKey(const Key('complete.technician_recommendation')), 'Replace seals soon');
    await settle(tester, 5);
    expect(jobs.savedReports.last.technicianRecommendation, 'Replace seals soon');
    expect(jobs.savedReports.last.technicianNotes, 'Replaced the drive belt.');
    expect(jobs.savedReports.last.workMinutes, 90);
    expect(jobs.savedReports.last.travelMinutes, 5);
    expect(find.byKey(const Key('complete.save.saved')), findsOneWidget);

    await next(tester);
    expect(counter(tester), 'Step 5 of 6 · Signature');
    expect(find.byKey(const Key('signature.capture')), findsOneWidget);
    await next(tester);
    expect(counter(tester), 'Step 6 of 6 · Review');
    expect(find.text('Service'), findsOneWidget); // the sub job on Review
    expect(find.text("Get the customer's signature"), findsOneWidget);

    // Submit is blocked until the signature exists.
    await tester.tap(find.byKey(const Key('complete.submit')));
    await settle(tester);
    expect(jobs.completions, isEmpty);

    container(tester)
        .read(signatureDraftProvider('7').notifier)
        .save(SignatureDraft(png: kTinyPng, capturedAt: DateTime(2026, 11, 12)));
    await settle(tester, 2);
    expect(find.text('Everything needed is filled in.'), findsOneWidget);
    expect(find.text('Signature captured'), findsOneWidget);

    await tester.tap(find.byKey(const Key('complete.submit')));
    await settle(tester);
    final sent = jobs.completions.single;
    expect(sent.draft.technicianNotes, 'Replaced the drive belt.');
    expect((sent.draft.subJobId, sent.draft.workLocation), ('5', kSuggestion));
    expect(sent.signature, startsWith('data:image/png;base64,'));
    expect(find.text('Job completed.'), findsOneWidget);
    expect(find.byType(CompletionWizardScreen), findsNothing);
  });

  testWidgets('system back goes to the previous step, then leaves from the first', (tester) async {
    await open(tester);
    await next(tester);
    expect(counter(tester), startsWith('Step 2 of'));
    await tester.binding.handlePopRoute();
    await settle(tester, 3);
    expect(counter(tester), startsWith('Step 1 of'));
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(find.byKey(const Key('complete.stepCounter')), findsNothing);
    expect(find.text('open'), findsOneWidget);
  });

  testWidgets('Review lists what is missing; Fix jumps to the step and shows the field error', (tester) async {
    await open(tester);
    for (var i = 0; i < 5; i++) {
      await next(tester);
    }
    expect(counter(tester), 'Step 6 of 6 · Review');
    expect(find.byKey(const Key('complete.issues')), findsOneWidget);
    expect(find.text('Add notes on the work done'), findsOneWidget);
    expect(find.text('Enter the work time'), findsOneWidget);
    // One sub job: preselected. Location: from the site. Neither is missing.
    expect(find.text('Choose the sub job'), findsNothing);
    expect(find.text('Enter where the work was done'), findsNothing);

    await tester.tap(find.text('Fix').first);
    await settle(tester, 3);
    expect(counter(tester), 'Step 4 of 6 · Notes and time');
    expect(find.text('Describe the work done.'), findsOneWidget);
    expect(find.text('Enter the work time.'), findsOneWidget);
  });

  testWidgets('no sub job chosen and no location: Review blocks; Fix opens Work done', (tester) async {
    jobs.details['7'] = Ok(
      withWork(
        realDetail().copyWith(requiresSignature: false),
        options: const [
          SubJobOption(id: '4', name: 'Hose replacement'),
          SubJobOption(id: '5', name: 'Service'),
        ],
        suggestion: null,
      ),
    );
    await open(tester);
    for (var i = 0; i < 5; i++) {
      await next(tester);
    }
    expect(find.text('Choose the sub job'), findsOneWidget);
    expect(find.text('Enter where the work was done'), findsOneWidget);
    await tester.tap(find.byKey(const Key('complete.submit')));
    await settle(tester);
    expect(jobs.completions, isEmpty);

    await tester.tap(find.text('Fix').first);
    await settle(tester, 3);
    expect(counter(tester), 'Step 1 of 6 · Work done');
    expect(find.text('Choose the sub job'), findsOneWidget); // field error
    expect(find.text('Enter where the work was done'), findsOneWidget);
  });

  testWidgets('missing_to_complete from the server shows on Review', (tester) async {
    final d = withWork(realDetail().copyWith(requiresSignature: false));
    jobs.details['7'] = Ok(
      d.copyWith(actions: d.actions.copyWith(missingToComplete: const {'answers.12': 'Answer the run hours.'})),
    );
    await open(tester);
    for (var i = 0; i < 5; i++) {
      await next(tester);
    }
    expect(find.text('Answer the run hours.'), findsOneWidget);
  });

  testWidgets('a very large total asks for confirmation', (tester) async {
    jobs.details['7'] = Ok(withWork(realDetail().copyWith(requiresSignature: false)));
    await open(tester);
    await next(tester);
    await next(tester);
    await next(tester);
    await tester.enterText(find.byKey(const Key('complete.technician_notes')), 'Overhaul');
    await tester.enterText(find.byKey(const Key('complete.work_minutes')), '800');
    await next(tester);
    await next(tester);
    await tester.tap(find.byKey(const Key('complete.submit')));
    await settle(tester);
    expect(find.byKey(const Key('complete.largeTotal')), findsOneWidget);
    expect(find.text("That's 13 h 20 min in total. Submit anyway?"), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await settle(tester);
    expect(jobs.completions, isEmpty);

    await tester.tap(find.byKey(const Key('complete.submit')));
    await settle(tester);
    await tester.tap(find.text('Submit anyway'));
    await settle(tester);
    expect(jobs.completions, hasLength(1));
  });

  testWidgets('422 from /complete: the server message shows on Review and on the field', (tester) async {
    jobs
      ..details['7'] = Ok(withWork(realDetail().copyWith(requiresSignature: false)))
      ..actionResults['complete'] = const Err(
        ValidationFailure(
          serverMessage: 'The technician notes must be at least 10 characters.',
          fieldErrors: {
            'technician_notes': ['The technician notes must be at least 10 characters.'],
          },
        ),
      );
    await open(tester);
    await next(tester);
    await next(tester);
    await next(tester);
    await tester.enterText(find.byKey(const Key('complete.technician_notes')), 'Short');
    await tester.enterText(find.byKey(const Key('complete.work_minutes')), '30');
    await next(tester);
    await next(tester);
    await tester.tap(find.byKey(const Key('complete.submit')));
    await settle(tester);
    // Snackbar + Review issue.
    expect(find.text('The technician notes must be at least 10 characters.'), findsNWidgets(2));
    expect(find.byType(CompletionWizardScreen), findsOneWidget);

    await tester.tap(find.text('Fix'));
    await settle(tester, 3);
    expect(counter(tester), 'Step 4 of 6 · Notes and time');
    // The text field keeps what was typed.
    expect(find.text('Short'), findsOneWidget);
  });

  testWidgets('offline submit: queued on the phone; the wizard closes', (tester) async {
    jobs
      ..details['7'] = Ok(withWork(realDetail().copyWith(requiresSignature: false)))
      ..actionResults['complete'] = const Err(NetworkFailure(NetworkIssue.noConnection));
    await open(tester);
    await next(tester);
    await next(tester);
    await next(tester);
    await tester.enterText(find.byKey(const Key('complete.technician_notes')), 'Replaced belt');
    await tester.enterText(find.byKey(const Key('complete.work_minutes')), '30');
    await next(tester);
    await next(tester);
    await tester.tap(find.byKey(const Key('complete.submit')));
    await settle(tester);
    expect(find.text('Saved on this phone. The job completes when you have signal.'), findsOneWidget);
    expect(find.byType(CompletionWizardScreen), findsNothing);
    expect(jobs.completions, hasLength(1)); // tried once; it stays queued for the next sync
  });

  testWidgets('custom form: checklist step first; required answers block Submit', (tester) async {
    jobs.details['7'] = Ok(
      withWork(realDetail()).copyWith(
        requiresSignature: false,
        reportFields: const [
          ReportField(key: 'oil', label: 'Oil level checked', type: ReportFieldType.checkbox, required: true),
          ReportField(
            key: 'state',
            label: 'Machine state',
            type: ReportFieldType.choice,
            options: [
              FieldOption(value: 'ok', label: 'Running'),
              FieldOption(value: 'down', label: 'Down'),
            ],
          ),
          ReportField(key: 'pic', label: 'Nameplate photo', type: ReportFieldType.unsupported, required: true),
        ],
      ),
    );
    await open(tester);
    expect(counter(tester), 'Step 1 of 7 · Work done');
    await next(tester);
    expect(counter(tester), 'Step 2 of 7 · Checklist');
    expect(find.text('Oil level checked (required)'), findsOneWidget);
    expect(find.text("This question can't be answered in the app yet."), findsOneWidget);

    for (var i = 0; i < 5; i++) {
      await next(tester);
    }
    expect(find.text('Answer “Oil level checked”'), findsOneWidget);
    await tester.tap(find.text('Fix').first);
    await settle(tester, 3);
    expect(counter(tester), 'Step 2 of 7 · Checklist');
    expect(find.text('Answer this question.'), findsOneWidget);

    await tester.tap(find.text('Oil level checked (required)'));
    await tester.pump();
    await tester.tap(find.text('Choose…'));
    await settle(tester, 3);
    await tester.tap(find.text('Running').last);
    await settle(tester, 3);
    final draft = container(tester).read(completionProvider('7')).draft!;
    expect(draft.answers, {'oil': true, 'state': 'ok'});
    expect(find.text('Answer this question.'), findsNothing);
    await tester.scrollUntilVisible(find.byKey(const Key('complete.next')), 100, scrollable: body);
  });
}
