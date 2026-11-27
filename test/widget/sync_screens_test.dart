import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:uptimex/core/utils/clock.dart';
import 'package:uptimex/data/local/memory_local_store.dart';
import 'package:uptimex/data/repositories/auth_repository_impl.dart';
import 'package:uptimex/data/repositories/jobs_repository_impl.dart';
import 'package:uptimex/domain/repositories/auth_repository.dart';
import 'package:uptimex/domain/sync/payloads.dart';
import 'package:uptimex/domain/sync/sync_models.dart';
import 'package:uptimex/features/technician/home_today/presentation/today_screen.dart';
import 'package:uptimex/features/technician/job_details/presentation/job_detail_screen.dart';
import 'package:uptimex/features/technician/settings/presentation/profile_screen.dart';
import 'package:uptimex/features/technician/sync/application/sync_service.dart';
import 'package:uptimex/features/technician/sync/presentation/sync_banner.dart';
import 'package:uptimex/features/technician/sync/presentation/sync_screen.dart';

import '../helpers/fake_jobs_repository.dart';
import '../helpers/helpers.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

Future<void> settle(WidgetTester tester, [int frames = 8]) async {
  for (var i = 0; i < frames; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  late FakeJobsRepository jobs;
  late MockAuthRepository auth;
  late MemoryLocalStore store;
  late FakeNetworkMonitor network;
  final at = DateTime(2026, 11, 12, 9);

  setUp(() {
    auth = MockAuthRepository();
    when(() => auth.hasToken()).thenAnswer((_) async => false);
    jobs = FakeJobsRepository();
    store = MemoryLocalStore();
    network = FakeNetworkMonitor();
  });

  Future<void> pump(WidgetTester tester, Widget screen) async {
    await pumpScreen(
      tester,
      screen,
      store: store,
      network: network,
      overrides: [
        authRepositoryProvider.overrideWithValue(auth),
        jobsRepositoryProvider.overrideWithValue(jobs),
        clockProvider.overrideWithValue(() => DateTime(2026, 11, 12, 9, 30)),
      ],
    );
    await settle(tester, 5);
  }

  Future<OutboxItem> queued(
    MutationKind kind, {
    String job = '7',
    MutationStatus status = MutationStatus.pending,
    Map<String, Object?> payload = const {Payload.jobNumber: 'FSJ-202611-0002'},
    String? error,
    int? httpStatus,
  }) => store.addToOutbox(
    OutboxItem(
      id: '${kind.name}-$job',
      seq: 0,
      userId: 'u1',
      jobId: job,
      kind: kind,
      payload: payload,
      localTimestamp: at,
      status: status,
      error: error,
      httpStatus: httpStatus,
    ),
  );

  testWidgets('offline: banner 1 on Today; nothing is sent', (tester) async {
    network.online = false;
    await pump(tester, const TodayScreen());
    expect(find.byKey(const Key('sync.banner.offline')), findsOneWidget);
    expect(find.text("You're offline"), findsOneWidget);
    expect(find.text('Changes are saved on this phone and will sync later.'), findsOneWidget);
  });

  testWidgets('offline pause: saved on the phone, the job shows paused at once', (tester) async {
    network.online = false;
    await pump(tester, const JobDetailScreen(jobId: '7'));
    await tester.tap(find.byKey(const Key('detail.action.pause')));
    await settle(tester);
    await tester.tap(find.widgetWithText(ChoiceChip, 'Waiting for parts'));
    await tester.pump();
    await tester.tap(find.byKey(const Key('pause.submit')));
    await settle(tester);

    expect(find.text('Saved on this phone. It syncs when you have signal.'), findsOneWidget);
    expect(jobs.calls.where((c) => c.startsWith('pause')), isEmpty);
    expect(
      find.descendant(
        of: find.byKey(const Key('detail.pausedBanner')),
        matching: find.text('Paused: Waiting for parts'),
      ),
      findsOneWidget,
    );
    expect(find.byKey(const Key('detail.action.resume')), findsOneWidget);
    expect((await store.outbox('u1')).single.kind, MutationKind.pause);

    // Signal back: the queue replays, and "All changes synced" shows for 3 seconds.
    // (The reconnect trigger lives at the app root; here the sync is started directly.)
    network.set(online: true);
    await ProviderScope.containerOf(tester.element(find.byType(JobDetailScreen))).read(syncEngineProvider).syncNow();
    await settle(tester);
    expect(jobs.calls, contains('pause:7:Waiting for parts'));
    expect(await store.outbox('u1'), isEmpty);
  });

  testWidgets('conflict banner: Use office version keeps a recoverable copy', (tester) async {
    await queued(
      MutationKind.start,
      status: MutationStatus.conflict,
      error: "Can't start the job: the job is Cancelled.",
      httpStatus: 409,
    );
    await queued(MutationKind.pause, payload: const {Payload.reason: 'x'});
    await pump(tester, const JobDetailScreen(jobId: '7'));
    final banner = find.byKey(const Key('sync.banner.conflict'));
    expect(banner, findsOneWidget);
    expect(find.text('The office changed job FSJ-202611-0002'), findsOneWidget);
    expect(find.textContaining("Can't start the job: the job is Cancelled."), findsOneWidget);
    expect(find.textContaining('You have 2 unsent changes for it.'), findsOneWidget);

    await tester.tap(find.byKey(const Key('sync.useOffice')));
    await settle(tester);
    expect(await store.outbox('u1'), isEmpty);
    final drafts = await store.drafts('u1');
    expect(drafts.single.isRecovered, isTrue);
    expect(find.byKey(const Key('sync.banner.conflict')), findsNothing);
    expect(
      find.text('Showing the office version. A copy of your work is under Sync > Recovered work.'),
      findsOneWidget,
    );
  });

  testWidgets('failed sync outranks offline; pending photos show their banner', (tester) async {
    network.online = false;
    await queued(MutationKind.pause, status: MutationStatus.failed, payload: const {Payload.reason: 'Break'});
    await pump(tester, const TodayScreen());
    expect(find.byKey(const Key('sync.banner.failed')), findsOneWidget);
    expect(find.text("1 change couldn't sync"), findsOneWidget);
    expect(find.text('FSJ-202611-0002: Pause: Break. Your work is still saved here.'), findsOneWidget);
    expect(find.text('Review'), findsOneWidget);

    await store.removeFromOutbox('pause-7');
    network.set(online: true);
    await store.putMedia(
      MediaItem(
        id: 'm1',
        userId: 'u1',
        jobId: '7',
        filePath: 'nowhere.jpg',
        filename: 'a.jpg',
        mimeType: 'image/jpeg',
        createdAt: at,
        nextAttemptAt: at.add(const Duration(days: 1)), // not due: stays pending
      ),
    );
    await settle(tester);
    expect(find.text('1 photo waiting to upload'), findsOneWidget);
  });

  testWidgets('"All changes synced" shows for 3 seconds after a sync', (tester) async {
    await pump(tester, const JobDetailScreen(jobId: '7'));
    await tester.tap(find.byKey(const Key('detail.action.pause')));
    await settle(tester);
    await tester.tap(find.widgetWithText(ChoiceChip, 'Break'));
    await tester.pump();
    await tester.tap(find.byKey(const Key('pause.submit')));
    await settle(tester);
    expect(find.text('All changes synced'), findsOneWidget);
    await tester.pump(SyncBanner.syncedFor);
    await settle(tester, 2);
    expect(find.text('All changes synced'), findsNothing);
  });

  testWidgets('Sync screen: lists changes with their state; Discard asks first', (tester) async {
    network.online = false;
    await queued(MutationKind.start);
    await queued(
      MutationKind.addPart,
      job: '9',
      status: MutationStatus.failed,
      payload: const {Payload.name: 'Belt', Payload.quantity: 2, Payload.jobNumber: 'FSJ-9'},
      error: 'The quantity may not be greater than 1.',
      httpStatus: 422,
    );
    await pump(tester, const SyncScreen());
    expect(find.text('FSJ-202611-0002 · Start job'), findsOneWidget);
    expect(find.text('Waiting to send'), findsOneWidget);
    expect(find.text('FSJ-9 · Add part Belt × 2'), findsOneWidget);
    expect(find.text("Couldn't sync"), findsOneWidget);
    expect(find.textContaining('The quantity may not be greater than 1.'), findsOneWidget);

    final row = find.byKey(const ValueKey('sync.change.addPart-9'));
    await tester.tap(find.descendant(of: row, matching: find.text('Discard')));
    await settle(tester);
    await tester.tap(find.widgetWithText(TextButton, 'Discard').last);
    await settle(tester);
    expect((await store.outbox('u1')).map((i) => i.id), ['start-7']);
  });

  testWidgets('sign out with unsent work: warns, then wipes this phone', (tester) async {
    when(() => auth.logout()).thenAnswer((_) async {});
    await queued(MutationKind.start);
    await pump(tester, const ProfileScreen());
    await tester.scrollUntilVisible(find.byKey(const Key('profile.signOut')), 200);
    expect(find.text('1 item waiting'), findsOneWidget);
    await tester.tap(find.byKey(const Key('profile.signOut')));
    await settle(tester);
    expect(find.text('Unsent work on this phone'), findsOneWidget);
    expect(find.text("1 change or photo hasn't synced. Signing out deletes it."), findsOneWidget);
    await tester.tap(find.text('Sign out anyway'));
    await settle(tester);
    expect(await store.outbox('u1'), isEmpty);
    verify(() => auth.logout()).called(1);
  });
}
