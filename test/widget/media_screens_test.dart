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
import 'package:uptimex/domain/entities/job_media.dart';
import 'package:uptimex/domain/entities/job_status.dart';
import 'package:uptimex/domain/repositories/auth_repository.dart';
import 'package:uptimex/features/technician/job_details/presentation/job_detail_screen.dart';
import 'package:uptimex/features/technician/parts/presentation/parts_catalogue_screen.dart';
import 'package:uptimex/features/technician/photos/application/photos_providers.dart';
import 'package:uptimex/features/technician/signature/application/signature_draft.dart';
import 'package:uptimex/features/technician/signature/presentation/signature_screen.dart';
import 'package:uptimex/features/technician/sync/application/sync_service.dart';

import '../helpers/fake_jobs_repository.dart';
import '../helpers/helpers.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

JobDetail realDetail() => JobDetailDto.fromBody(loadFixture('real/job_detail.json'))!.toEntity();

/// Opens [screen] on top of a plain page, so the screen can pop itself.
class _Host extends StatelessWidget {
  const _Host(this.screen);
  final Widget screen;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: TextButton(
        onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen)),
        child: const Text('open'),
      ),
    ),
  );
}

/// Pumps through animations. Not pumpAndSettle: the job's work timer ticks forever.
Future<void> settle(WidgetTester tester, [int frames = 8]) async {
  for (var i = 0; i < frames; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

final Finder _mainList = find.descendant(of: find.byType(ListView), matching: find.byType(Scrollable)).first;

void main() {
  late FakeJobsRepository jobs;
  late MockAuthRepository auth;
  PhotoPicker? picker;

  setUp(() {
    auth = MockAuthRepository();
    when(() => auth.hasToken()).thenAnswer((_) async => false);
    jobs = FakeJobsRepository();
    picker = null;
  });

  Future<void> pump(WidgetTester tester, Widget screen) async {
    await pumpScreen(
      tester,
      screen,
      overrides: [
        authRepositoryProvider.overrideWithValue(auth),
        jobsRepositoryProvider.overrideWithValue(jobs),
        clockProvider.overrideWithValue(() => DateTime(2026, 11, 12, 9, 30)),
        if (picker != null) photoPickerProvider.overrideWithValue(picker!),
      ],
    );
    await settle(tester, 5);
  }

  ProviderContainer containerOf(WidgetTester tester, Type screen) =>
      ProviderScope.containerOf(tester.element(find.byType(screen)));

  group('Parts', () {
    testWidgets('lists parts with total; remove asks first, then re-fetches', (tester) async {
      final base = realDetail();
      jobs.details['7'] = Ok(
        base.copyWith(
          parts: const [
            JobPart(id: 'p1', code: 'IRSN54672522', name: 'Drive belt', quantity: 2, unitPrice: 1500),
            JobPart(id: 'p2', name: 'Oil filter', unitPrice: 800),
          ],
        ),
      );
      await pump(tester, const JobDetailScreen(jobId: '7'));
      await tester.scrollUntilVisible(find.byKey(const Key('parts.add')), 300, scrollable: _mainList);
      expect(find.text('Drive belt'), findsOneWidget);
      expect(find.text('IRSN54672522 · Qty 2 · KES 1,500'), findsOneWidget);
      expect(find.text('Total: KES 3,800'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('parts.remove.p1')));
      await settle(tester);
      expect(find.text('Drive belt will be taken off this job.'), findsOneWidget);
      await tester.tap(find.text('Remove'));
      await settle(tester);
      expect(jobs.calls, containsAllInOrder(['removePart:7:p1', 'job:7']));
      expect(find.text('Drive belt'), findsNothing);
      expect(find.text('Part removed.'), findsOneWidget);
    });

    testWidgets('completed job: parts and photos are read-only', (tester) async {
      final base = realDetail();
      jobs.details['7'] = Ok(
        base.copyWith(
          job: base.job.copyWith(status: JobStatus.completed),
          parts: const [JobPart(id: 'p1', name: 'Drive belt')],
        ),
      );
      await pump(tester, const JobDetailScreen(jobId: '7'));
      await tester.scrollUntilVisible(find.text('Drive belt'), 300, scrollable: _mainList);
      expect(find.byKey(const Key('parts.add')), findsNothing);
      expect(find.byKey(const ValueKey('parts.remove.p1')), findsNothing);
      expect(find.byKey(const Key('photos.camera')), findsNothing);
      expect(find.byKey(const Key('signature.capture')), findsNothing);
    });

    testWidgets('catalogue: debounced search, REAL results, quantity, add', (tester) async {
      await pump(tester, const _Host(PartsCatalogueScreen(jobId: '7')));
      await tester.tap(find.text('open'));
      await settle(tester);
      expect(find.text('Type at least 2 letters of a part name or code.'), findsOneWidget);

      await tester.enterText(find.byKey(const Key('parts.search')), 'i');
      await tester.pump(PartsCatalogueScreen.debounce);
      await tester.enterText(find.byKey(const Key('parts.search')), 'ir');
      await tester.pump(const Duration(milliseconds: 200));
      expect(jobs.calls.where((c) => c.startsWith('catalogue')), isEmpty); // still typing
      await tester.pump(PartsCatalogueScreen.debounce);
      await settle(tester, 3);
      expect(jobs.calls.where((c) => c.startsWith('catalogue')), ['catalogue:7:ir']);
      expect(find.text('Ingersoll Rand parts'), findsOneWidget);

      final item = find.byKey(const ValueKey('parts.item.696'));
      await tester.scrollUntilVisible(item, 200, scrollable: find.byType(Scrollable).last);
      expect(find.descendant(of: item, matching: find.text('KES 16,531')), findsOneWidget);
      expect(find.text('Price on request'), findsWidgets);

      await tester.tap(item);
      await settle(tester);
      await tester.tap(find.byKey(const Key('parts.qty.plus')));
      await tester.pump();
      expect(find.text('2'), findsOneWidget);
      await tester.tap(find.byKey(const Key('parts.addToJob')));
      await settle(tester);
      expect(jobs.calls, contains('addPart:7:696:2'));
      expect(find.text('Part added.'), findsOneWidget);
      expect(find.byType(PartsCatalogueScreen), findsNothing); // closed after adding
    });

    testWidgets('add fails with 422: the field error shows in the sheet', (tester) async {
      jobs.actionResults['addPart'] = const Err(
        ValidationFailure(
          fieldErrors: {
            'quantity': ['The quantity may not be greater than 5.'],
          },
        ),
      );
      await pump(tester, const _Host(PartsCatalogueScreen(jobId: '7')));
      await tester.tap(find.text('open'));
      await settle(tester);
      await tester.enterText(find.byKey(const Key('parts.search')), 'belt');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await settle(tester, 3);
      await tester.tap(find.byKey(const ValueKey('parts.item.11305')));
      await settle(tester);
      await tester.tap(find.byKey(const Key('parts.addToJob')));
      await settle(tester);
      expect(find.text('The quantity may not be greater than 5.'), findsOneWidget);
      expect(find.byType(PartsCatalogueScreen), findsOneWidget);
    });
  });

  group('Photos', () {
    testWidgets('pick, remove one, caption, upload one by one; thumbnails appear', (tester) async {
      picker = (_) async => [
        PhotoUpload(bytes: kTinyPng, filename: 'a.png', mimeType: 'image/png'),
        PhotoUpload(bytes: kTinyPng, filename: 'b.png', mimeType: 'image/png'),
        PhotoUpload(bytes: kTinyPng, filename: 'c.png', mimeType: 'image/png'),
      ];
      await pump(tester, const JobDetailScreen(jobId: '7'));
      await tester.scrollUntilVisible(find.byKey(const Key('photos.camera')), 300, scrollable: _mainList);
      // Fully on screen, not under the sticky bottom bar.
      await tester.ensureVisible(find.byKey(const Key('photos.camera')));
      await tester.pump();
      expect(find.text('No photos yet.'), findsOneWidget);
      await tester.tap(find.byKey(const Key('photos.camera')));
      await settle(tester);

      expect(find.text('Upload 3 photos'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('photos.unpick.2')));
      await tester.pump();
      expect(find.text('Upload 2 photos'), findsOneWidget);
      await tester.enterText(find.byKey(const Key('photos.caption')), 'Worn belt');
      await tester.tap(find.byKey(const Key('photos.upload')));
      await settle(tester);

      // The media outbox uploads one photo per request, each with the caption.
      expect(jobs.uploads.map((u) => (u.photos.single.filename, u.caption)), [
        ('a.png', 'Worn belt'),
        ('b.png', 'Worn belt'),
      ]);
      expect(find.text('Photos uploaded.'), findsOneWidget);
      expect(jobs.calls, containsAllInOrder(['addPhotos:7:1', 'job:7']));
      await tester.scrollUntilVisible(find.byKey(const ValueKey('photos.thumb.ph1')), 300, scrollable: _mainList);
      expect(find.byKey(const ValueKey('photos.thumb.ph2')), findsOneWidget);
      expect(find.byKey(const Key('photos.queued')), findsNothing);
      expect(jobs.calls, contains('photo:7:ph1')); // fetched with auth, not Image.network
    });

    testWidgets('camera denied -> plain explanation, nothing uploaded', (tester) async {
      picker = (s) async => throw PhotoAccessDenied(s);
      await pump(tester, const JobDetailScreen(jobId: '7'));
      await tester.scrollUntilVisible(find.byKey(const Key('photos.camera')), 300, scrollable: _mainList);
      // Fully on screen, not under the sticky bottom bar.
      await tester.ensureVisible(find.byKey(const Key('photos.camera')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('photos.camera')));
      await settle(tester);
      expect(find.text("Camera access is off. Turn it on in your phone's settings."), findsOneWidget);
      expect(jobs.uploads, isEmpty);
    });

    testWidgets('no signal: the photo waits on the phone, then uploads when sync runs', (tester) async {
      picker = (_) async => [PhotoUpload(bytes: kTinyPng, filename: 'a.png', mimeType: 'image/png')];
      jobs.actionResults['addPhotos'] = const Err(NetworkFailure(NetworkIssue.noConnection));
      await pump(tester, const JobDetailScreen(jobId: '7'));
      await tester.scrollUntilVisible(find.byKey(const Key('photos.gallery')), 300, scrollable: _mainList);
      // Fully on screen, not under the sticky bottom bar.
      await tester.ensureVisible(find.byKey(const Key('photos.gallery')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('photos.gallery')));
      await settle(tester);
      await tester.tap(find.byKey(const Key('photos.upload')));
      await settle(tester);
      expect(find.text('Saved on this phone. The photos upload when you have signal.'), findsOneWidget);
      await tester.scrollUntilVisible(find.byKey(const Key('photos.queued')), 300, scrollable: _mainList);
      expect(find.text('1 photo on this phone'), findsOneWidget);

      jobs.actionResults.remove('addPhotos');
      await containerOf(tester, JobDetailScreen).read(syncEngineProvider).syncNow(force: true);
      await settle(tester);
      expect(jobs.uploads, hasLength(2)); // the failed try, then the upload
      expect(find.byKey(const Key('photos.queued')), findsNothing);
      await tester.scrollUntilVisible(find.byKey(const ValueKey('photos.thumb.ph1')), 300, scrollable: _mainList);
    });
  });

  group('Signature', () {
    testWidgets('Save needs a real signature; Undo; saved as a PNG draft', (tester) async {
      await pump(tester, const _Host(SignatureScreen(jobId: '7')));
      await tester.tap(find.text('open'));
      await settle(tester);
      FilledButton save() => tester.widget<FilledButton>(
        find.descendant(of: find.byKey(const Key('signature.save')), matching: find.byType(FilledButton)),
      );
      expect(save().onPressed, isNull);

      final pad = find.byKey(const Key('signature.pad'));
      await tester.drag(pad, const Offset(40, 0));
      await tester.pump();
      expect(find.text('Draw a full signature to save.'), findsOneWidget);
      expect(save().onPressed, isNull);

      await tester.drag(pad, const Offset(250, 30));
      await tester.pump();
      expect(save().onPressed, isNotNull);
      await tester.tap(find.byKey(const Key('signature.undo')));
      await tester.pump();
      expect(save().onPressed, isNull);

      await tester.drag(pad, const Offset(250, 30));
      await tester.pump();
      await tester.runAsync(() async {
        await tester.tap(find.byKey(const Key('signature.save')));
        await Future<void>.delayed(const Duration(milliseconds: 500));
      });
      await settle(tester);
      expect(find.byType(SignatureScreen), findsNothing);
      expect(find.text('Signature saved.'), findsOneWidget);
      final draft = containerOf(tester, _Host).read(signatureDraftProvider('7'))!;
      expect(draft.png.sublist(0, 4), [0x89, 0x50, 0x4E, 0x47]);
      expect(draft.capturedAt, DateTime(2026, 11, 12, 9, 30));
    });

    testWidgets('job detail: capture prompt, then the local draft with Delete', (tester) async {
      await pump(tester, const JobDetailScreen(jobId: '7'));
      // The REAL job requires a signature.
      await tester.scrollUntilVisible(find.byKey(const Key('signature.capture')), 300, scrollable: _mainList);
      expect(find.text('A customer signature is needed to complete this job.'), findsOneWidget);

      containerOf(tester, JobDetailScreen)
          .read(signatureDraftProvider('7').notifier)
          .save(SignatureDraft(png: kTinyPng, capturedAt: DateTime(2026, 11, 12)));
      await settle(tester, 2);
      expect(find.byKey(const Key('signature.draft')), findsOneWidget);
      expect(find.text("Saved on this phone. It's sent when you complete the job."), findsOneWidget);

      // A stray tap doesn't erase it: Delete asks first, Cancel keeps it.
      await tester.tap(find.byKey(const Key('signature.delete')));
      await settle(tester, 2);
      await tester.tap(find.text('Cancel'));
      await settle(tester, 2);
      expect(find.byKey(const Key('signature.draft')), findsOneWidget);

      await tester.tap(find.byKey(const Key('signature.delete')));
      await settle(tester, 2);
      await tester.tap(find.byKey(const Key('signature.delete.confirm')));
      await settle(tester, 2);
      expect(find.byKey(const Key('signature.draft')), findsNothing);
      expect(find.byKey(const Key('signature.capture')), findsOneWidget);
    });

    testWidgets('a signed job shows the server signature (fetched with auth)', (tester) async {
      final base = realDetail();
      jobs.details['7'] = Ok(
        base.copyWith(
          job: base.job.copyWith(status: JobStatus.completed),
          signature: SignatureInfo(signedBy: 'Jane', signedAt: DateTime(2026, 11, 12, 10)),
        ),
      );
      await pump(tester, const JobDetailScreen(jobId: '7'));
      await tester.scrollUntilVisible(find.textContaining('Signed by Jane'), 300, scrollable: _mainList);
      expect(jobs.calls, contains('signature:7'));
      expect(find.byKey(const Key('signature.capture')), findsNothing);
    });
  });
}
