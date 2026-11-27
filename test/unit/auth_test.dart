import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:uptimex/core/config/app_config.dart';
import 'package:uptimex/core/errors/failure.dart';
import 'package:uptimex/core/errors/result.dart';
import 'package:uptimex/core/network/dio_client.dart';
import 'package:uptimex/core/storage/token_storage.dart';
import 'package:uptimex/data/local/drift_local_store.dart';
import 'package:uptimex/data/local/memory_local_store.dart';
import 'package:uptimex/data/repositories/auth_repository_impl.dart';
import 'package:uptimex/domain/entities/user.dart';
import 'package:uptimex/domain/repositories/auth_repository.dart';
import 'package:uptimex/domain/sync/sync_models.dart';
import 'package:uptimex/features/auth/application/auth_controller.dart';
import 'package:uptimex/router.dart';

import '../helpers/helpers.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

const jane = User(id: '42', name: 'Jane Wanjiku', email: 'jane@example.com');

void main() {
  late MockAuthRepository repo;

  late MemoryLocalStore store;

  ProviderContainer makeContainer() {
    final c = ProviderContainer(
      overrides: [
        appConfigProvider.overrideWithValue(testConfig),
        authRepositoryProvider.overrideWithValue(repo),
        localStoreProvider.overrideWithValue(store),
        customerTokenStorageProvider.overrideWithValue(InMemoryTokenStorage()),
      ],
    );
    addTearDown(c.dispose);
    // Keep the controller alive for the whole test.
    c.listen(authControllerProvider, (_, _) {});
    return c;
  }

  /// Lets the controller's microtask-scheduled restore finish.
  Future<AuthState> settle(ProviderContainer c) async {
    for (var i = 0; i < 5; i++) {
      await Future<void>.delayed(Duration.zero);
    }
    return c.read(authControllerProvider);
  }

  setUp(() {
    repo = MockAuthRepository();
    store = MemoryLocalStore();
    when(() => repo.clearLocalSession()).thenAnswer((_) async {});
    when(() => repo.logout()).thenAnswer((_) async {});
  });

  group('session restore', () {
    test('no saved token -> unauthenticated', () async {
      when(() => repo.hasToken()).thenAnswer((_) async => false);
      final c = makeContainer();
      expect(c.read(authControllerProvider), isA<AuthRestoring>());
      final s = await settle(c);
      expect(s, isA<Unauthenticated>());
      expect((s as Unauthenticated).reason, SignedOutReason.none);
    });

    test('valid token -> authenticated with /me user', () async {
      when(() => repo.hasToken()).thenAnswer((_) async => true);
      when(() => repo.me()).thenAnswer((_) async => const Ok(jane));
      final s = await settle(makeContainer());
      expect((s as Authenticated).user, jane);
      expect(s.profileStale, isFalse);
    });

    test('expired token -> session expired, local token cleared', () async {
      when(() => repo.hasToken()).thenAnswer((_) async => true);
      when(() => repo.me()).thenAnswer((_) async => const Err(UnauthorizedFailure()));
      final s = await settle(makeContainer());
      expect((s as Unauthenticated).reason, SignedOutReason.sessionExpired);
      verify(() => repo.clearLocalSession()).called(1);
    });

    test('offline with a saved token -> stays signed in (offline-first)', () async {
      when(() => repo.hasToken()).thenAnswer((_) async => true);
      when(() => repo.me()).thenAnswer((_) async => const Err(NetworkFailure(NetworkIssue.noConnection)));
      when(() => repo.cachedUser()).thenAnswer((_) async => null);
      final s = await settle(makeContainer());
      expect(s, isA<Authenticated>());
      expect((s as Authenticated).profileStale, isTrue);
      verifyNever(() => repo.clearLocalSession());
    });

    test('offline start uses the profile last seen on this phone', () async {
      when(() => repo.hasToken()).thenAnswer((_) async => true);
      when(() => repo.me()).thenAnswer((_) async => const Err(NetworkFailure(NetworkIssue.noConnection)));
      when(() => repo.cachedUser()).thenAnswer((_) async => jane);
      final s = await settle(makeContainer()) as Authenticated;
      expect((s.user, s.profileStale), (jane, true));
    });

    group('"Remember me" off, next app start', () {
      setUp(() async {
        await store.writeSetting(kSessionOnlySetting, '1');
        when(() => repo.hasToken()).thenAnswer((_) async => true);
        when(() => repo.cachedUser()).thenAnswer((_) async => jane);
        when(() => repo.me()).thenAnswer((_) async => const Err(NetworkFailure(NetworkIssue.noConnection)));
      });

      test('signs out when nothing is waiting to upload', () async {
        final s = await settle(makeContainer());
        expect(s, isA<Unauthenticated>());
        verify(() => repo.clearLocalSession()).called(1);
      });

      test('keeps the session while the technician has unsent work (no signal needed)', () async {
        await store.addToOutbox(
          OutboxItem(
            id: 'a',
            seq: 0,
            userId: jane.id,
            jobId: '7',
            kind: MutationKind.start,
            payload: const {},
            localTimestamp: DateTime(2026, 11, 27),
          ),
        );
        final s = await settle(makeContainer());
        expect(s, isA<Authenticated>());
        verifyNever(() => repo.clearLocalSession());
      });
    });
  });

  test('401 from any request (e.g. logout-all elsewhere) -> session expired', () async {
    when(() => repo.hasToken()).thenAnswer((_) async => true);
    when(() => repo.me()).thenAnswer((_) async => const Ok(jane));
    final c = makeContainer();
    await settle(c);
    c.read(sessionEventsProvider).add(SessionEvent.unauthorized);
    final s = await settle(c);
    expect((s as Unauthenticated).reason, SignedOutReason.sessionExpired);
    verify(() => repo.clearLocalSession()).called(1);
  });

  group('login / logout', () {
    setUp(() => when(() => repo.hasToken()).thenAnswer((_) async => false));

    test('success -> authenticated', () async {
      when(
        () => repo.login(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).thenAnswer((_) async => const Ok(jane));
      final c = makeContainer();
      await settle(c);
      final failure = await c.read(authControllerProvider.notifier).login(email: 'jane@example.com', password: 'pw');
      expect(failure, isNull);
      expect(c.read(authControllerProvider), isA<Authenticated>());
    });

    test('failure is returned and state stays unauthenticated', () async {
      when(
        () => repo.login(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).thenAnswer(
        (_) async => const Err(
          ValidationFailure(
            fieldErrors: {
              'email': ['bad'],
            },
          ),
        ),
      );
      final c = makeContainer();
      await settle(c);
      final failure = await c.read(authControllerProvider.notifier).login(email: 'x@y.z', password: 'pw');
      expect(failure, isA<ValidationFailure>());
      expect(c.read(authControllerProvider), isA<Unauthenticated>());
    });

    test('logout -> signed out', () async {
      when(
        () => repo.login(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).thenAnswer((_) async => const Ok(jane));
      final c = makeContainer();
      await settle(c);
      await c.read(authControllerProvider.notifier).login(email: 'a@b.c', password: 'pw');
      await c.read(authControllerProvider.notifier).logout();
      expect((c.read(authControllerProvider) as Unauthenticated).reason, SignedOutReason.signedOut);
    });

    test('shared phone: a session ending or a new sign-in clears the response cache', () async {
      when(
        () => repo.login(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).thenAnswer((_) async => const Ok(jane));
      final c = makeContainer();
      await settle(c);
      await store.writeCache('summary', '{"previous":"technician"}', DateTime(2026));
      await c.read(authControllerProvider.notifier).login(email: 'jane@example.com', password: 'pw');
      expect(store.cache, isEmpty);

      await store.writeCache('jobs:active:1', '[]', DateTime(2026));
      await c.read(authControllerProvider.notifier).logout();
      expect(store.cache, isEmpty);
    });
  });

  group('router guard', () {
    test('restoring -> splash', () {
      expect(authRedirect(const AuthRestoring(), AppRoutes.today), AppRoutes.splash);
      expect(authRedirect(const AuthRestoring(), AppRoutes.splash), isNull);
    });

    test('signed out -> login, from anywhere', () {
      expect(authRedirect(const Unauthenticated(), AppRoutes.today), AppRoutes.login);
      expect(authRedirect(const Unauthenticated(), AppRoutes.profile), AppRoutes.login);
      expect(authRedirect(const Unauthenticated(), AppRoutes.login), isNull);
    });

    test('signed in -> away from login and splash, otherwise stay', () {
      const a = Authenticated(jane);
      expect(authRedirect(a, AppRoutes.login), AppRoutes.today);
      expect(authRedirect(a, AppRoutes.splash), AppRoutes.today);
      expect(authRedirect(a, AppRoutes.profile), isNull);
    });
  });
}
