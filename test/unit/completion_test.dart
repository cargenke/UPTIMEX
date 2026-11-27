import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uptimex/core/errors/failure.dart';
import 'package:uptimex/core/errors/result.dart';
import 'package:uptimex/core/network/dio_client.dart';
import 'package:uptimex/core/storage/token_storage.dart';
import 'package:uptimex/data/api/jobs_api.dart';
import 'package:uptimex/data/dto/job_detail_dto.dart';
import 'package:uptimex/data/dto/report_parsers.dart';
import 'package:uptimex/data/local/memory_local_store.dart';
import 'package:uptimex/data/repositories/jobs_repository_impl.dart';
import 'package:uptimex/data/sync/sync_engine.dart';
import 'package:uptimex/domain/completion_rules.dart';
import 'package:uptimex/domain/entities/job_detail.dart';
import 'package:uptimex/domain/entities/job_status.dart';
import 'package:uptimex/domain/entities/report.dart';
import 'package:uptimex/domain/sync/payloads.dart';
import 'package:uptimex/domain/sync/sync_models.dart';
import 'package:uptimex/features/technician/jobs/application/jobs_providers.dart';
import 'package:uptimex/features/technician/report/application/completion_controller.dart';
import 'package:uptimex/features/technician/signature/application/signature_draft.dart';
import 'package:uptimex/features/technician/sync/application/sync_service.dart';

import '../helpers/fake_jobs_repository.dart';
import '../helpers/helpers.dart';

JobDetail realDetail() => JobDetailDto.fromBody(loadFixture('real/job_detail.json'))!.toEntity();

void main() {
  group('parsing GUESSED report.fields', () {
    test('select with option objects; required flag', () {
      final f = parseReportField({
        'key': 'oil',
        'label': 'Oil level',
        'type': 'select',
        'required': 1,
        'options': [
          {'value': 'ok', 'label': 'OK'},
          {'value': 'low', 'label': 'Low'},
        ],
      })!;
      expect((f.key, f.label, f.type, f.required), ('oil', 'Oil level', ReportFieldType.choice, true));
      expect(f.options.map((o) => '${o.value}:${o.label}'), ['ok:OK', 'low:Low']);
    });

    test('variants: name/question keys, option strings and maps, text with options is a choice', () {
      expect(parseReportField({'name': 'a', 'question': 'Q', 'type': 'textarea'})!.type, ReportFieldType.multiline);
      expect(parseReportField({'id': 3, 'type': 'yes_no'})!.type, ReportFieldType.checkbox);
      final f = parseReportField({
        'key': 'b',
        'options': ['x', 'y'],
      })!;
      expect(f.type, ReportFieldType.choice);
      expect(f.label, 'b'); // no label -> key
      expect(
        parseReportField({
          'key': 'c',
          'type': 'radio',
          'options': {'1': 'One'},
        })!.options.single.label,
        'One',
      );
    });

    test('photo / signature / unknown types are unsupported; no key -> skipped', () {
      expect(parseReportField({'key': 'p', 'type': 'photo'})!.type, ReportFieldType.unsupported);
      expect(parseReportField({'key': 's', 'type': 'hologram'})!.type, ReportFieldType.unsupported);
      expect(parseReportField({'label': 'no key'}), isNull);
    });

    test('documented shape: answers are keyed by id, not key; answer pre-fills', () {
      final f = parseReportField({
        'id': 12,
        'label': 'Run hours',
        'key': 'run_hours',
        'type': 'number',
        'options': null,
        'required': true,
        'answer': '1234',
      })!;
      expect(
        (f.key, f.label, f.type, f.required, f.initialValue),
        ('12', 'Run hours', ReportFieldType.number, true, '1234'),
      );
    });

    test('REAL detail has no fields; injected fields reach the entity', () {
      expect(realDetail().reportFields, isEmpty);
      final body = loadFixture('real/job_detail.json');
      ((body['data'] as Map<String, dynamic>)['report'] as Map<String, dynamic>)['fields'] = [
        {'key': 'oil', 'type': 'checkbox', 'value': true},
      ];
      final f = JobDetailDto.fromBody(body)!.toEntity().reportFields.single;
      expect((f.key, f.initialValue), ('oil', true));
    });
  });

  group('validateCompletion', () {
    const fields = [
      ReportField(key: 'oil', label: 'Oil OK', type: ReportFieldType.checkbox, required: true),
      ReportField(key: 'hours', label: 'Run hours', type: ReportFieldType.number, required: true),
      ReportField(key: 'pic', label: 'Photo', type: ReportFieldType.unsupported, required: true),
      ReportField(key: 'note', label: 'Note', type: ReportFieldType.text),
    ];
    List<IssueKind> kinds(ReportDraft d, {bool sigRequired = true, bool hasSig = false}) => validateCompletion(
      draft: d,
      fields: fields,
      signatureRequired: sigRequired,
      hasSignature: hasSig,
    ).map((i) => i.kind).toList();

    test('everything missing', () {
      expect(kinds(const ReportDraft()), [
        IssueKind.workLocationMissing,
        IssueKind.requiredAnswer, // oil (unticked)
        IssueKind.requiredAnswer, // hours
        IssueKind.notesMissing,
        IssueKind.workMissing,
        IssueKind.signatureMissing,
      ]);
    });

    test('an unticked required checkbox counts as missing; unsupported never blocks', () {
      final issues = validateCompletion(
        draft: const ReportDraft(answers: {'oil': false, 'hours': 12}),
        fields: fields,
        signatureRequired: false,
        hasSignature: false,
      );
      expect(issues.where((i) => i.kind == IssueKind.requiredAnswer).map((i) => i.field), ['oil']);
    });

    test('negative or huge minutes are invalid; complete draft passes', () {
      const ok = ReportDraft(
        technicianNotes: 'Replaced belt',
        workMinutes: 90,
        answers: {'oil': true, 'hours': 3},
        workLocation: 'Mlolongo quarry, gate 2',
      );
      expect(kinds(ok, hasSig: true), isEmpty);
      expect(kinds(ok.copyWith(travelMinutes: -1), hasSig: true), [IssueKind.minutesInvalid]);
      expect(kinds(ok.copyWith(breakMinutes: kMaxFieldMinutes + 1), hasSig: true), [IssueKind.minutesInvalid]);
      expect(kinds(ok, sigRequired: false), isEmpty);
    });

    test('sub job (when required) and work location are checked on the Work step', () {
      List<CompletionIssue> check(ReportDraft d, {required bool subJobRequired}) => validateCompletion(
        draft: d,
        fields: const [],
        signatureRequired: false,
        hasSignature: false,
        subJobRequired: subJobRequired,
      ).where((i) => i.step == CompletionStep.work).toList();

      const base = ReportDraft(technicianNotes: 'x', workMinutes: 1);
      expect(check(base, subJobRequired: true).map((i) => i.kind), [
        IssueKind.subJobMissing,
        IssueKind.workLocationMissing,
      ]);
      expect(
        check(base.copyWith(workLocation: '   '), subJobRequired: false).single.kind,
        IssueKind.workLocationMissing,
      );
      expect(
        check(base.copyWith(workLocation: 'x' * 256), subJobRequired: false).single.kind,
        IssueKind.workLocationTooLong,
      );
      expect(check(base.copyWith(subJobId: '4', workLocation: 'Gate 2'), subJobRequired: true), isEmpty);
    });

    test('missing_to_complete adds only what the app does not check itself', () {
      final issues = issuesFromMissing({
        'sub_job_id': 'Choose the sub job.',
        'work_location': 'Enter where the work was done.',
        'signature': 'Signature needed.',
        'answers.12': 'Answer the run hours.',
      });
      expect(issues.map((i) => (i.step, i.field, i.message)), [
        (CompletionStep.checklist, 'answers.12', 'Answer the run hours.'),
      ]);
    });

    test('server 422 keys map to steps', () {
      final issues = issuesFromServer({
        'sub_job_id': ['Choose the sub job.'],
        'work_location': ['Enter where the work was done.'],
        'answers.oil': ['Required.'],
        'signature': ['Bad image.'],
        'work_minutes': ['Too big.'],
        'photo_caption': ['x'],
        'empty': [],
      });
      expect(issues.map((i) => (i.step, i.message)), [
        (CompletionStep.work, 'Choose the sub job.'),
        (CompletionStep.work, 'Enter where the work was done.'),
        (CompletionStep.checklist, 'Required.'),
        (CompletionStep.signature, 'Bad image.'),
        (CompletionStep.notes, 'Too big.'),
        (CompletionStep.photos, 'x'),
      ]);
    });

    test('parseMinutes', () {
      expect(parseMinutes(''), (null, true));
      expect(parseMinutes(' 45 '), (45, true));
      expect(parseMinutes('4a').$2, isFalse);
    });
  });

  group('JobsApi report and complete', () {
    late FakeAdapter adapter;
    JobsRepositoryImpl repo() {
      adapter = FakeAdapter((_) => (status: 200, body: {'message': 'ok'}));
      return JobsRepositoryImpl(
        JobsApi(
          createDio(
            config: testConfig,
            tokenStorage: InMemoryTokenStorage('t'),
            onUnauthorized: () {},
            adapter: adapter,
          ),
        ),
      );
    }

    Object? body(int i) {
      final d = adapter.requests[i].data;
      return d is String ? jsonDecode(d) : d;
    }

    const draft = ReportDraft(
      technicianNotes: '  Replaced belt  ',
      technicianRecommendation: 'Replace the seals within 2 weeks',
      travelMinutes: 20,
      workMinutes: 90,
      answers: {'12': '1234'},
      subJobId: '4',
      workLocation: ' Mlolongo quarry, gate 2 ',
    );

    test('PUT /report sends every report key; blanks as null; sub job as a number', () async {
      await repo().saveReport('7', draft);
      expect((adapter.requests.single.method, adapter.requests.single.path), ('PUT', '/jobs/7/report'));
      expect(body(0), {
        'technician_notes': 'Replaced belt',
        'technician_recommendation': 'Replace the seals within 2 weeks',
        'customer_comments': null,
        'travel_minutes': 20,
        'work_minutes': 90,
        'break_minutes': null,
        'answers': {'12': '1234'},
        'sub_job_id': 4,
        'work_location': 'Mlolongo quarry, gate 2',
        'work_latitude': null,
        'work_longitude': null,
      });
    });

    test('POST /complete is JSON; never sends parts, photos or images; drops empty values', () async {
      await repo().complete('7', draft, signatureDataUri: 'data:image/png;base64,AAA');
      expect((adapter.requests.single.method, adapter.requests.single.path), ('POST', '/jobs/7/complete'));
      final b = body(0)! as Map<String, dynamic>;
      expect(b, {
        'technician_notes': 'Replaced belt',
        'technician_recommendation': 'Replace the seals within 2 weeks',
        'travel_minutes': 20,
        'work_minutes': 90,
        'answers': {'12': '1234'},
        'sub_job_id': 4,
        'work_location': 'Mlolongo quarry, gate 2',
        'signature': 'data:image/png;base64,AAA',
      });
      for (final k in ['parts', 'photos', 'photos[]', 'images', 'photo_caption', 'customer_comments']) {
        expect(b.containsKey(k), isFalse, reason: k);
      }
    });
  });

  group('CompletionController', () {
    late FakeJobsRepository fake;
    late MemoryLocalStore store;
    late ProviderContainer c;
    final now = DateTime(2026, 11, 12, 11);

    setUp(() {
      fake = FakeJobsRepository();
      store = MemoryLocalStore();
      c = ProviderContainer(
        retry: (_, _) => null,
        overrides: [
          jobsRepositoryProvider.overrideWithValue(fake),
          reportAutosaveDelayProvider.overrideWithValue(Duration.zero),
          ...offlineOverrides(store: store),
        ],
      );
      addTearDown(c.dispose);
    });

    CompletionController ctrl([String id = '7']) => c.read(completionProvider(id).notifier);
    CompletionState state([String id = '7']) => c.read(completionProvider(id));
    Future<void> tick() async {
      for (var i = 0; i < 5; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 1));
      }
    }

    JobDetail pausedAfter45Min() {
      final base = realDetail();
      return base.copyWith(
        job: base.job.copyWith(status: JobStatus.paused),
        timeline: [
          TimelineEvent(status: 'in_progress', at: DateTime(2026, 11, 12, 9)),
          TimelineEvent(status: 'paused', at: DateTime(2026, 11, 12, 9, 45)),
        ],
      );
    }

    test('pre-fills work and break minutes from the timer', () async {
      await ctrl().ensureDraft(pausedAfter45Min(), now: now);
      final s = state();
      expect((s.draft!.workMinutes, s.draft!.breakMinutes, s.prefilledFromTimer), (45, 75, true));
    });

    test("server values win; a job left running for days isn't pre-filled", () async {
      await ctrl().ensureDraft(
        pausedAfter45Min().copyWith(report: const JobReport(workMinutes: 30, technicianNotes: 'x')),
        now: now,
      );
      expect((state().draft!.workMinutes, state().draft!.technicianNotes), (30, 'x'));

      // The REAL job has been in progress since 3 Nov: more than a week.
      await ctrl('other').ensureDraft(realDetail(), now: now);
      expect(state('other').draft!.workMinutes, isNull);
    });

    test('ensureDraft runs once: later refreshes keep the edits', () async {
      await ctrl().ensureDraft(realDetail(), now: now);
      ctrl().edit((d) => d.copyWith(technicianNotes: 'mine'));
      await ctrl().ensureDraft(
        realDetail().copyWith(report: const JobReport(technicianNotes: 'server')),
        now: now,
      );
      expect(state().draft!.technicianNotes, 'mine');
    });

    test('the draft is kept on the phone and restored (e.g. after a restart)', () async {
      await ctrl().ensureDraft(realDetail(), now: now);
      ctrl().edit((d) => d.copyWith(technicianNotes: 'kept', workMinutes: 42));
      await tick();
      expect(await store.readDraft('u1', DraftEntry.reportKey('7')), isNotNull);

      // A fresh controller (new app session) on the same phone store.
      final c2 = ProviderContainer(
        overrides: [
          jobsRepositoryProvider.overrideWithValue(fake),
          ...offlineOverrides(store: store),
        ],
      );
      addTearDown(c2.dispose);
      await c2.read(completionProvider('7').notifier).ensureDraft(realDetail(), now: now);
      final d = c2.read(completionProvider('7')).draft!;
      expect((d.technicianNotes, d.workMinutes), ('kept', 42));
    });

    test('edits autosave to PUT /report through the queue; one save after quick edits', () async {
      await ctrl().ensureDraft(realDetail(), now: now);
      ctrl()
        ..edit((d) => d.copyWith(technicianNotes: 'a'))
        ..edit((d) => d.copyWith(technicianNotes: 'ab'));
      await tick();
      expect(fake.savedReports.map((r) => r.technicianNotes), ['ab']);
      expect((state().saveStatus, state().dirty), (DraftSaveStatus.saved, false));
    });

    test('offline save is queued (latest wins); no save when the server disallows it', () async {
      fake.actionResults['saveReport'] = const Err(NetworkFailure(NetworkIssue.noConnection));
      await ctrl().ensureDraft(realDetail(), now: now);
      ctrl().edit((d) => d.copyWith(technicianNotes: 'a'));
      await tick();
      ctrl().edit((d) => d.copyWith(technicianNotes: 'ab'));
      await tick();
      expect(state().saveStatus, DraftSaveStatus.queued);
      final queued = await store.outbox('u1');
      expect(queued, hasLength(1)); // coalesced
      expect(reportDraftFromMap(queued.single.payload[Payload.report]).technicianNotes, 'ab');

      final base = realDetail();
      final noSave = base.copyWith(
        job: base.job.copyWith(id: '8'),
        actions: const JobActions(canComplete: true),
      );
      await ctrl('8').ensureDraft(noSave, now: now);
      ctrl('8').edit((d) => d.copyWith(technicianNotes: 'b'));
      await tick();
      expect(fake.calls.where((x) => x == 'saveReport:8'), isEmpty);
    });

    test('submit: sends the signature, clears local drafts, refreshes the job', () async {
      final sub = c.listen(jobDetailProvider('7'), (_, _) {});
      addTearDown(sub.close);
      await c.read(jobDetailBaseProvider('7').future);
      final sig = SignatureDraft(png: kTinyPng, capturedAt: now);
      c.read(signatureDraftProvider('7').notifier).save(sig);
      await ctrl().ensureDraft(realDetail(), now: now);
      ctrl().edit((d) => d.copyWith(technicianNotes: 'Done', workMinutes: 60));

      expect(await ctrl().submit(signature: sig), isA<Sent>());
      expect(fake.completions.single.signature, sig.dataUri);
      expect(fake.completions.single.draft.technicianNotes, 'Done');
      expect((state().completed, state().completedOffline, state().draft), (true, false, null));
      expect(c.read(signatureDraftProvider('7')), isNull);
      await tick();
      expect(await store.readDraft('u1', DraftEntry.reportKey('7')), isNull);
      expect((await c.read(jobDetailBaseProvider('7').future)).job.status, JobStatus.completed);
      expect(fake.savedReports, isEmpty); // the pending autosave was cancelled
    });

    test('submit offline: queued; the job shows completed; it completes when the signal returns', () async {
      fake.actionResults['complete'] = const Err(NetworkFailure(NetworkIssue.noConnection));
      final sub = c.listen(jobDetailProvider('7'), (_, _) {});
      addTearDown(sub.close);
      await c.read(jobDetailBaseProvider('7').future);
      await ctrl().ensureDraft(realDetail(), now: now);
      ctrl().edit((d) => d.copyWith(technicianNotes: 'Done', workMinutes: 60));

      expect(await ctrl().submit(), isA<Queued>());
      expect(state().completedOffline, isTrue);
      await tick();
      expect(c.read(jobDetailProvider('7')).value!.job.status, JobStatus.completed);
      expect((await store.outbox('u1')).map((i) => i.kind), [MutationKind.complete]);

      fake.actionResults.remove('complete');
      await c.read(syncEngineProvider).syncNow(force: true);
      expect(fake.completions, hasLength(2));
      expect(await store.outbox('u1'), isEmpty);
    });

    test('submit 422 (online): field errors on their steps; not left in the queue', () async {
      fake.actionResults['complete'] = const Err(
        ValidationFailure(
          fieldErrors: {
            'technician_notes': ['Too short.'],
          },
        ),
      );
      await ctrl().ensureDraft(realDetail(), now: now);
      ctrl().edit((d) => d.copyWith(technicianNotes: 'x'));
      final outcome = await ctrl().submit();
      expect((outcome! as Rejected).failure, isA<ValidationFailure>());
      expect(state().serverIssues.single.step, CompletionStep.notes);
      expect(state().serverIssues.single.message, 'Too short.');
      expect((state().submitting, state().draft!.technicianNotes), (false, 'x'));
      expect((await store.outbox('u1')).where((i) => i.kind == MutationKind.complete), isEmpty);
    });
  });
}
