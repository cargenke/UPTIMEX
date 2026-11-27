import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:mocktail/mocktail.dart';
import 'package:uptimex/core/errors/failure.dart';
import 'package:uptimex/core/errors/result.dart';
import 'package:uptimex/core/theme/theme_extensions.dart';
import 'package:uptimex/core/widgets/status_banner.dart';
import 'package:uptimex/data/local/memory_local_store.dart';
import 'package:uptimex/data/repositories/auth_repository_impl.dart';
import 'package:uptimex/domain/entities/user.dart';
import 'package:uptimex/domain/repositories/auth_repository.dart';
import 'package:uptimex/features/auth/application/auth_controller.dart';
import 'package:uptimex/features/auth/presentation/login_screen.dart';
import 'package:uptimex/features/customer/data/customer_session_repository.dart';
import 'package:uptimex/features/customer/domain/customer_account.dart';

import '../helpers/helpers.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

class MockCustomerSessionRepository extends Mock implements CustomerSessionRepository {}

void main() {
  late MockAuthRepository repo;

  setUp(() {
    repo = MockAuthRepository();
    when(() => repo.hasToken()).thenAnswer((_) async => false);
    when(() => repo.clearLocalSession()).thenAnswer((_) async {});
  });

  /// Opens the login screen on the technician tab (the last role used on this phone).
  Future<void> pumpLogin(WidgetTester tester) async {
    final store = MemoryLocalStore();
    await store.writeSetting(kLastRoleSetting, 'technician');
    await pumpScreen(
      tester,
      const LoginScreen(),
      store: store,
      overrides: [authRepositoryProvider.overrideWithValue(repo)],
    );
    await tester.pumpAndSettle();
  }

  Future<void> fillAndSubmit(WidgetTester tester) async {
    await tester.enterText(find.byKey(const Key('login.email')), 'jane@example.com');
    await tester.enterText(find.byKey(const Key('login.password')), 'secret');
    await tester.tap(find.byKey(const Key('login.submit')));
    await tester.pumpAndSettle();
  }

  group('customer mode', () {
    late MockCustomerSessionRepository customers;
    late MemoryLocalStore store;

    setUp(() {
      customers = MockCustomerSessionRepository();
      when(() => customers.hasToken()).thenAnswer((_) async => false);
      when(() => repo.cachedUser()).thenAnswer((_) async => null);
      store = MemoryLocalStore();
    });

    Future<void> pumpFresh(WidgetTester tester) async {
      await pumpScreen(
        tester,
        const LoginScreen(),
        store: store,
        overrides: [
          authRepositoryProvider.overrideWithValue(repo),
          customerSessionRepositoryProvider.overrideWithValue(customers),
        ],
      );
      await tester.pumpAndSettle();
    }

    testWidgets('a fresh install opens on Customer; a customer code signs in; the server message shows', (
      tester,
    ) async {
      when(
        () => customers.login(
          login: any(named: 'login'),
          password: any(named: 'password'),
        ),
      ).thenAnswer(
        (_) async =>
            const Err(UnauthorizedFailure(serverMessage: 'Wrong login or password.', code: 'invalid_credentials')),
      );
      await pumpFresh(tester);
      expect(find.text('Email or customer code'), findsOneWidget);
      expect(find.text('Forgot your password? Contact your service coordinator.'), findsNothing);

      await tester.enterText(find.byKey(const Key('login.email')), 'C-TOY-C00011'); // not an email: allowed
      await tester.enterText(find.byKey(const Key('login.password')), 'secret');
      await tester.tap(find.byKey(const Key('login.submit')));
      await tester.pumpAndSettle();
      verify(() => customers.login(login: 'C-TOY-C00011', password: 'secret')).called(1);
      verifyNever(
        () => repo.login(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      );
      expect(find.text('Wrong login or password.'), findsOneWidget);
    });

    group('remember me', () {
      setUp(() {
        when(
          () => customers.login(
            login: any(named: 'login'),
            password: any(named: 'password'),
          ),
        ).thenAnswer(
          (_) async => const Ok(CustomerAccount(id: '9', name: 'Spendrite')),
        );
        when(() => customers.clearLocalSession()).thenAnswer((_) async {});
      });

      Future<void> signIn(WidgetTester tester, {bool untick = false}) async {
        await pumpFresh(tester);
        if (untick) {
          await tester.tap(find.byKey(const Key('login.remember')));
          await tester.pump();
        }
        await tester.enterText(find.byKey(const Key('login.email')), 'ops@spendrite.co.ke');
        await tester.enterText(find.byKey(const Key('login.password')), 'secret');
        await tester.tap(find.byKey(const Key('login.submit')));
        await tester.pumpAndSettle();
      }

      bool ticked(WidgetTester tester) => tester.widget<Checkbox>(find.byType(Checkbox)).value!;

      testWidgets('on by default: the email is kept and filled in next time', (tester) async {
        await signIn(tester);
        expect(await store.readSetting(kRememberedLoginSetting), 'ops@spendrite.co.ke');
        expect(await store.readSetting(kSessionOnlySetting), '0');

        await tester.pumpWidget(const SizedBox());
        await pumpFresh(tester);
        expect(ticked(tester), isTrue);
        expect(find.text('ops@spendrite.co.ke'), findsOneWidget);
      });

      testWidgets('off: no email kept, the box stays off, and the next app start signs out', (tester) async {
        await signIn(tester, untick: true);
        expect(await store.readSetting(kRememberedLoginSetting), '');
        expect(await store.readSetting(kSessionOnlySetting), '1');

        // A new app start: the session is cleared instead of restored.
        when(() => customers.hasToken()).thenAnswer((_) async => true);
        await tester.pumpWidget(const SizedBox());
        await pumpFresh(tester);
        verify(() => customers.clearLocalSession()).called(greaterThanOrEqualTo(1));
        verifyNever(() => customers.me());
        expect(await store.readSetting(kSessionOnlySetting), '0');
        expect(ticked(tester), isFalse);
        expect(find.text('ops@spendrite.co.ke'), findsNothing);
      });
    });

    testWidgets('switching to Technician: email label and checks; the choice is remembered', (tester) async {
      await pumpFresh(tester);
      await tester.tap(find.byKey(const Key('login.role.technician')));
      await tester.pumpAndSettle();
      expect(find.text('Email'), findsOneWidget);
      expect(find.text('Forgot your password? Contact your service coordinator.'), findsOneWidget);
      expect(await store.readSetting(kLastRoleSetting), 'technician');

      await tester.enterText(find.byKey(const Key('login.email')), 'C-TOY-C00011');
      await tester.tap(find.byKey(const Key('login.submit')));
      await tester.pumpAndSettle();
      expect(find.text('Enter a valid email address'), findsOneWidget);
    });
  });

  testWidgets('shows name, tagline and required-field errors', (tester) async {
    await pumpLogin(tester);
    expect(find.text('UptimeX'), findsOneWidget);
    expect(find.text('Keep every machine running.'), findsOneWidget);

    await tester.tap(find.byKey(const Key('login.submit')));
    await tester.pumpAndSettle();
    expect(find.text('Enter your email'), findsOneWidget);
    expect(find.text('Enter your password'), findsOneWidget);
    verifyNever(
      () => repo.login(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    );
  });

  testWidgets('rejects a malformed email locally', (tester) async {
    await pumpLogin(tester);
    await tester.enterText(find.byKey(const Key('login.email')), 'jane@');
    await tester.enterText(find.byKey(const Key('login.password')), 'x');
    await tester.tap(find.byKey(const Key('login.submit')));
    await tester.pumpAndSettle();
    expect(find.text('Enter a valid email address'), findsOneWidget);
  });

  testWidgets('422 field errors appear under the field', (tester) async {
    when(
      () => repo.login(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenAnswer(
      (_) async => const Err(
        ValidationFailure(
          fieldErrors: {
            'email': ['These credentials do not match our records.'],
          },
        ),
      ),
    );
    await pumpLogin(tester);
    await fillAndSubmit(tester);
    expect(find.text('These credentials do not match our records.'), findsOneWidget);
    expect(find.byKey(const Key('login.errorBanner')), findsNothing);
  });

  testWidgets('network failure shows an error banner with icon and text', (tester) async {
    when(
      () => repo.login(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenAnswer((_) async => const Err(NetworkFailure(NetworkIssue.noConnection)));
    await pumpLogin(tester);
    await fillAndSubmit(tester);
    final banner = find.byKey(const Key('login.errorBanner'));
    expect(banner, findsOneWidget);
    expect(find.descendant(of: banner, matching: find.byIcon(LucideIcons.circleAlert)), findsOneWidget);
    expect(find.descendant(of: banner, matching: find.text("Couldn't sign in")), findsOneWidget);
    expect(find.text('No connection. Check your signal and try again.'), findsOneWidget);
  });

  // hive-test answers a wrong password with HTTP 401 (not 422).
  testWidgets('wrong password (401) shows invalid-credentials, not session expired', (tester) async {
    when(
      () => repo.login(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenAnswer((_) async => const Err(UnauthorizedFailure(serverMessage: "That email and password don't match.")));
    await pumpLogin(tester);
    await fillAndSubmit(tester);
    expect(find.text('Email or password is incorrect'), findsOneWidget);
    expect(find.byKey(const Key('login.sessionExpiredBanner')), findsNothing);
  });

  testWidgets('submit is disabled while signing in (no double submit)', (tester) async {
    var calls = 0;
    when(
      () => repo.login(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenAnswer((_) async {
      calls++;
      await Future<void>.delayed(const Duration(seconds: 1));
      return const Ok(User(id: '1', name: 'Jane'));
    });
    await pumpLogin(tester);
    await tester.enterText(find.byKey(const Key('login.email')), 'jane@example.com');
    await tester.enterText(find.byKey(const Key('login.password')), 'secret');
    await tester.tap(find.byKey(const Key('login.submit')));
    await tester.pump();
    expect(find.text('Signing in'), findsOneWidget);
    await tester.tap(find.byKey(const Key('login.submit')), warnIfMissed: false);
    await tester.pump(const Duration(seconds: 2));
    expect(calls, 1);
  });

  // Review note 7: error crimson and brand red look alike, so every banner must
  // carry an icon and a text label, whatever its tone.
  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('every banner tone renders icon + title (${mode.name})', (tester) async {
      await pumpScreen(
        tester,
        Scaffold(
          body: ListView(
            children: [
              for (final tone in BannerTone.values)
                StatusBanner(
                  key: ValueKey(tone),
                  tone: tone,
                  icon: LucideIcons.info,
                  title: 'Title ${tone.name}',
                  detail: 'Detail',
                ),
            ],
          ),
        ),
        themeMode: mode,
      );
      for (final tone in BannerTone.values) {
        final banner = find.byKey(ValueKey(tone));
        expect(find.descendant(of: banner, matching: find.byType(Icon)), findsOneWidget);
        expect(find.descendant(of: banner, matching: find.text('Title ${tone.name}')), findsOneWidget);
      }
    });
  }
}
