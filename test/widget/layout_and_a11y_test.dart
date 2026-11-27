import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:uptimex/core/utils/clock.dart';
import 'package:uptimex/data/repositories/auth_repository_impl.dart';
import 'package:uptimex/data/repositories/jobs_repository_impl.dart';
import 'package:uptimex/domain/repositories/auth_repository.dart';
import 'package:uptimex/features/technician/app_shell.dart';
import 'package:uptimex/features/technician/home_today/presentation/today_screen.dart';
import 'package:uptimex/features/technician/job_details/presentation/job_detail_screen.dart';
import 'package:uptimex/features/technician/jobs/presentation/jobs_screen.dart';
import 'package:uptimex/features/technician/report/presentation/completion_wizard_screen.dart';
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
  late MockAuthRepository auth;

  setUp(() {
    auth = MockAuthRepository();
    when(() => auth.hasToken()).thenAnswer((_) async => false);
  });

  Future<void> pump(
    WidgetTester tester,
    Widget screen, {
    required Size size,
    double textScale = 1,
    ThemeMode theme = ThemeMode.light,
  }) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpScreen(
      tester,
      Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
          child: screen,
        ),
      ),
      themeMode: theme,
      overrides: [
        authRepositoryProvider.overrideWithValue(auth),
        jobsRepositoryProvider.overrideWithValue(FakeJobsRepository()),
        clockProvider.overrideWithValue(() => DateTime(2026, 11, 12, 9, 30)),
      ],
    );
    await settle(tester, 5);
  }

  group('adaptive shell', () {
    testWidgets('phone: bottom navigation, no rail or detail pane', (tester) async {
      await pump(
        tester,
        AppShell(currentIndex: 0, onSelect: (_) {}, body: const TodayScreen()),
        size: const Size(390, 844),
      );
      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.byKey(const Key('shell.rail')), findsNothing);
    });

    testWidgets('tablet: rail + list + detail pane; tapping a job opens it beside the list', (tester) async {
      await pump(
        tester,
        AppShell(currentIndex: 1, onSelect: (_) {}, body: const JobsScreen()),
        size: const Size(1280, 800),
      );
      expect(find.byKey(const Key('shell.rail')), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);
      expect(find.byKey(const Key('shell.noSelection')), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('jobs.7')));
      await settle(tester);
      expect(find.byType(JobDetailScreen), findsOneWidget);
      expect(find.text('FSJ-202611-0002'), findsWidgets);
      expect(find.byKey(const Key('detail.closePane')), findsOneWidget);
      // The list is still there.
      expect(find.byKey(const ValueKey('jobs.9')), findsOneWidget);

      await tester.tap(find.byKey(const Key('detail.closePane')));
      await settle(tester);
      expect(find.byKey(const Key('shell.noSelection')), findsOneWidget);
    });

    testWidgets('the selected job is shared state (Today and Jobs open the same pane)', (tester) async {
      await pump(
        tester,
        AppShell(currentIndex: 0, onSelect: (_) {}, body: const TodayScreen()),
        size: const Size(1000, 800),
      );
      final c = ProviderScope.containerOf(tester.element(find.byType(AppShell)));
      c.read(selectedJobProvider.notifier).select('7');
      await settle(tester);
      expect(find.byType(JobDetailScreen), findsOneWidget);
    });
  });

  // Large text (gloves, sunlight, eyesight) and dark mode must not overflow. Any
  // RenderFlex overflow fails the test.
  group('200% text, light and dark', () {
    const phone = Size(390, 844);
    for (final theme in [ThemeMode.light, ThemeMode.dark]) {
      testWidgets('Today (${theme.name})', (tester) async {
        await pump(tester, const TodayScreen(), size: phone, textScale: 2, theme: theme);
        expect(find.byKey(const Key('today.hero')), findsOneWidget);
      });

      testWidgets('Jobs (${theme.name})', (tester) async {
        await pump(tester, const JobsScreen(), size: phone, textScale: 2, theme: theme);
        expect(find.byKey(const ValueKey('jobs.7')), findsOneWidget);
      });

      testWidgets('Job detail (${theme.name})', (tester) async {
        await pump(
          tester,
          const JobDetailScreen(jobId: '7'),
          size: phone,
          textScale: 2,
          theme: theme,
        );
        expect(find.byKey(const Key('detail.action.pause')), findsOneWidget);
      });

      testWidgets('Completion wizard (${theme.name})', (tester) async {
        await pump(
          tester,
          const CompletionWizardScreen(jobId: '7'),
          size: phone,
          textScale: 2,
          theme: theme,
        );
        expect(find.byKey(const Key('complete.next')), findsOneWidget);
      });

      testWidgets('Sync (${theme.name})', (tester) async {
        await pump(tester, const SyncScreen(), size: phone, textScale: 2, theme: theme);
        expect(find.text('Everything is synced.'), findsOneWidget);
      });
    }
  });
}
