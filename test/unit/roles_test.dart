import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:uptimex/background_sync.dart';
import 'package:uptimex/core/config/app_config.dart';
import 'package:uptimex/core/errors/failure.dart';
import 'package:uptimex/core/errors/result.dart';
import 'package:uptimex/core/network/dio_client.dart';
import 'package:uptimex/core/network/error_mapper.dart';
import 'package:uptimex/core/session/app_role.dart';
import 'package:uptimex/core/storage/token_storage.dart';
import 'package:uptimex/data/local/drift_local_store.dart';
import 'package:uptimex/data/local/memory_local_store.dart';
import 'package:uptimex/data/repositories/auth_repository_impl.dart';
import 'package:uptimex/domain/entities/user.dart';
import 'package:uptimex/domain/repositories/auth_repository.dart';
import 'package:uptimex/features/auth/application/auth_controller.dart';
import 'package:uptimex/features/customer/data/customer_session_repository.dart';
import 'package:uptimex/features/customer/domain/customer_account.dart';
import 'package:uptimex/router.dart';

import '../helpers/helpers.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

class RecordingScheduler implements BackgroundScheduler {
  final calls = <String>[];

  @override
  Future<void> register() async => calls.add('register');

  @override
  Future<void> cancel() async => calls.add('cancel');
}

const Map<String, Object?> _account = {
  'id': 4,
  'name': 'CFAO MOBILITY',
  'email': 'cfao@example.com',
  'phone': '',
  'company': 'CFAO MOBILITY KENYA LIMITED',
  'card_code': 'C-TOY-C00011',
  'password_changed_at': null,
};

const _jane = User(id: '42', name: 'Jane Wanjiku', email: 'jane@example.com');

void main() {
  group('role guard', () {
    const tech = Authenticated(_jane);
    final customer = CustomerSignedIn(CustomerAccount.fromJson(_account)!);

    test('each role stays in its own tree', () {
      expect(authRedirect(tech, AppRoutes.today), isNull);
      expect(authRedirect(tech, AppRoutes.job('7')), isNull);
      expect(authRedirect(tech, AppRoutes.customerHome), AppRoutes.today);
      expect(authRedirect(customer, AppRoutes.customerHome), isNull);
      expect(authRedirect(customer, AppRoutes.today), AppRoutes.customerHome);
      expect(authRedirect(customer, AppRoutes.job('7')), AppRoutes.customerHome);
    });

    test('login and splash send each role home; signed out goes to login', () {
      for (final from in [AppRoutes.login, AppRoutes.splash]) {
        expect(authRedirect(tech, from), AppRoutes.today);
        expect(authRedirect(customer, from), AppRoutes.customerHome);
      }
      expect(authRedirect(const Unauthenticated(), AppRoutes.customerHome), AppRoutes.login);
      expect(authRedirect(const Unauthenticated(), AppRoutes.today), AppRoutes.login);
    });

    test('roles', () {
      expect(
        (tech.role, customer.role, const Unauthenticated().role),
        (
          AppRole.technician,
          AppRole.customer,
          null,
        ),
      );
    });
  });

  group('config', () {
    test('customer API defaults to the same server', () {
      expect(
        AppConfig.deriveCustomerBaseUrl('https://hive-test.cargen.org/api/technician/v1'),
        'https://hive-test.cargen.org/api/customer/v1',
      );
      expect(testConfig.customerBaseUrl, 'https://api.example.test/api/customer/v1');
      const explicit = AppConfig(
        flavor: Flavor.dev,
        baseUrl: 'https://a.test/api/technician/v1',
        customerBaseUrl: 'https://b.test/api/customer/v1',
        enableHttpLogs: false,
      );
      expect(explicit.customerBaseUrl, 'https://b.test/api/customer/v1');
    });

    test('a prod build refuses a test customer URL too', () {
      const bad = AppConfig(
        flavor: Flavor.prod,
        baseUrl: 'https://hive.cargen.org/api/technician/v1',
        customerBaseUrl: 'https://hive-test.cargen.org/api/customer/v1',
        enableHttpLogs: false,
      );
      expect(bad.validate, throwsStateError);
    });
  });

  test('error mapper keeps the customer API `code`', () {
    final f = mapStatus(422, {'message': 'Choose AMC or paid.', 'code': 'billing_choice_required'});
    expect(f, isA<ValidationFailure>());
    expect((f.code, f.serverMessage), ('billing_choice_required', 'Choose AMC or paid.'));
    expect(mapStatus(429, {'message': 'Locked', 'code': 'locked'}).code, 'locked');
    expect(mapStatus(409, {'message': 'Already completed'}).code, isNull);
  });

  test('a 5xx body never becomes user text; a 4xx message still does', () {
    expect(mapStatus(500, {'message': 'SQLSTATE[42S22]: Column not found'}).serverMessage, isNull);
    expect(mapStatus(503, {'message': 'Upstream down'}).serverMessage, isNull);
    expect(mapStatus(429, {'message': 'Too many attempts.'}).serverMessage, 'Too many attempts.');
  });

  group('customer session', () {
    late FakeAdapter adapter;
    late InMemoryTokenStorage customerTokens;
    late InMemoryTokenStorage technicianTokens;
    late MemoryLocalStore store;

    CustomerSessionRepository repo() => CustomerSessionRepository(
      dio: createDio(
        config: testConfig,
        baseUrl: testConfig.customerBaseUrl,
        tokenStorage: customerTokens,
        onUnauthorized: () {},
        adapter: adapter,
      ),
      tokens: customerTokens,
      deviceName: () async => 'UptimeX · Test',
      store: store,
    );

    setUp(() {
      customerTokens = InMemoryTokenStorage();
      technicianTokens = InMemoryTokenStorage('tech-token');
      store = MemoryLocalStore();
      adapter = FakeAdapter(
        (o) => switch (o.path) {
          '/auth/login' => (
            status: 200,
            body: {
              'token': 'cus_abc',
              'token_type': 'Bearer',
              'expires_at': '2027-01-12T09:30:00+03:00',
              'account': _account,
            },
          ),
          '/me' => (
            status: 200,
            body: {
              'account': _account,
              'product_lines': ['TVS'],
            },
          ),
          _ => (status: 200, body: {'message': 'ok'}),
        },
      );
    });

    test('sign-in with a customer code: no token sent; token kept; account cached', () async {
      final r = await repo().login(login: ' C-TOY-C00011 ', password: 'pw');
      expect(r.valueOrNull?.company, 'CFAO MOBILITY KENYA LIMITED');
      final req = adapter.requests.single;
      expect(req.uri.toString(), 'https://api.example.test/api/customer/v1/auth/login');
      expect(req.headers.containsKey('Authorization'), isFalse);
      expect(req.data, {'login': 'C-TOY-C00011', 'password': 'pw', 'device_name': 'UptimeX · Test'});
      expect(await customerTokens.read(), 'cus_abc');
      expect((await repo().cachedAccount())?.cardCode, 'C-TOY-C00011');
    });

    test('each client sends only its own role token', () async {
      await customerTokens.write('cus_abc');
      await repo().me();
      expect(adapter.requests.last.headers['Authorization'], 'Bearer cus_abc');

      final techAdapter = FakeAdapter((_) => (status: 200, body: {'data': <String, dynamic>{}}));
      final techDio = createDio(
        config: testConfig,
        tokenStorage: technicianTokens,
        onUnauthorized: () {},
        adapter: techAdapter,
      );
      await techDio.get<dynamic>('/me');
      expect(techAdapter.requests.single.uri.toString(), 'https://api.example.test/v1/me');
      expect(techAdapter.requests.single.headers['Authorization'], 'Bearer tech-token');
    });

    test('refusals carry the code and the customer-facing message', () async {
      adapter = FakeAdapter(
        (_) => (status: 401, body: {'message': 'Wrong login or password.', 'code': 'invalid_credentials'}),
      );
      final f = (await repo().login(login: 'x', password: 'y')).failureOrNull!;
      expect(f, isA<UnauthorizedFailure>());
      expect((f.code, f.serverMessage), ('invalid_credentials', 'Wrong login or password.'));
      expect(await customerTokens.read(), isNull);
    });

    test('sign-out forgets the token and the account even offline', () async {
      await customerTokens.write('cus_abc');
      await repo().me();
      adapter = FakeAdapter((_) => throw StateError('offline'));
      await repo().logout();
      expect(await customerTokens.read(), isNull);
      expect(await repo().cachedAccount(), isNull);
    });
  });

  group('AuthController with two roles', () {
    late MockAuthRepository techRepo;
    late InMemoryTokenStorage customerTokens;
    late MemoryLocalStore store;
    late FakeAdapter adapter;

    ProviderContainer make([List<Override> extra = const []]) {
      final c = ProviderContainer(
        overrides: [
          ...extra,
          appConfigProvider.overrideWithValue(testConfig),
          authRepositoryProvider.overrideWithValue(techRepo),
          localStoreProvider.overrideWithValue(store),
          customerTokenStorageProvider.overrideWithValue(customerTokens),
          customerSessionRepositoryProvider.overrideWith(
            (ref) => CustomerSessionRepository(
              dio: createDio(
                config: testConfig,
                baseUrl: testConfig.customerBaseUrl,
                tokenStorage: customerTokens,
                onUnauthorized: () {},
                adapter: adapter,
              ),
              tokens: customerTokens,
              deviceName: () async => 'Test',
              store: store,
            ),
          ),
        ],
      );
      addTearDown(c.dispose);
      c.listen(authControllerProvider, (_, _) {});
      return c;
    }

    Future<AuthState> settle(ProviderContainer c) async {
      for (var i = 0; i < 10; i++) {
        await Future<void>.delayed(Duration.zero);
      }
      return c.read(authControllerProvider);
    }

    setUp(() {
      techRepo = MockAuthRepository();
      when(() => techRepo.hasToken()).thenAnswer((_) async => false);
      when(() => techRepo.clearLocalSession()).thenAnswer((_) async {});
      when(() => techRepo.cachedUser()).thenAnswer((_) async => null);
      customerTokens = InMemoryTokenStorage();
      store = MemoryLocalStore();
      adapter = FakeAdapter(
        (o) => o.path == '/auth/login'
            ? (status: 200, body: {'token': 'cus_abc', 'account': _account})
            : (status: 200, body: {'account': _account}),
      );
    });

    test('a saved customer token restores the customer session', () async {
      await customerTokens.write('cus_abc');
      final s = await settle(make());
      expect(s, isA<CustomerSignedIn>());
      expect((s as CustomerSignedIn).account.cardCode, 'C-TOY-C00011');
    });

    test('a saved technician token wins over a customer one', () async {
      await customerTokens.write('cus_abc');
      when(() => techRepo.hasToken()).thenAnswer((_) async => true);
      when(() => techRepo.me()).thenAnswer((_) async => const Ok(_jane));
      expect(await settle(make()), isA<Authenticated>());
    });

    test('customer sign-in: one account at a time; the role is remembered; sign-out', () async {
      final c = make();
      await settle(c);
      expect(await c.read(lastRoleProvider.future), AppRole.customer); // first launch
      final f = await c.read(authControllerProvider.notifier).loginCustomer(login: 'C-TOY-C00011', password: 'pw');
      expect(f, isNull);
      expect(c.read(authControllerProvider), isA<CustomerSignedIn>());
      verify(() => techRepo.clearLocalSession()).called(1); // the technician token is gone
      expect(await store.readSetting(kLastRoleSetting), 'customer');

      await c.read(authControllerProvider.notifier).logout();
      expect(c.read(authControllerProvider), isA<Unauthenticated>());
      expect(await customerTokens.read(), isNull);
      verifyNever(() => techRepo.logout());
    });

    test('technician sign-in clears a leftover customer token', () async {
      await customerTokens.write('cus_old');
      when(() => techRepo.hasToken()).thenAnswer((_) async => true);
      when(() => techRepo.me()).thenAnswer((_) async => const Err(UnauthorizedFailure()));
      final c = make();
      await settle(c);
      when(
        () => techRepo.login(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).thenAnswer((_) async => const Ok(_jane));
      await c.read(authControllerProvider.notifier).login(email: 'jane@example.com', password: 'pw');
      expect(c.read(authControllerProvider), isA<Authenticated>());
      expect(await customerTokens.read(), isNull);
      expect(await store.readSetting(kLastRoleSetting), 'technician');
    });

    test('a 401 on the customer API ends the customer session', () async {
      await customerTokens.write('cus_abc');
      final c = make();
      await settle(c);
      c.read(sessionEventsProvider).add(SessionEvent.unauthorized);
      final s = await settle(c);
      expect((s as Unauthenticated).reason, SignedOutReason.sessionExpired);
      expect(await customerTokens.read(), isNull);
      verifyNever(() => techRepo.clearLocalSession());
    });

    test('background sync: registered for a technician, cancelled for a customer', () async {
      final scheduler = RecordingScheduler();
      when(() => techRepo.hasToken()).thenAnswer((_) async => true);
      when(() => techRepo.me()).thenAnswer((_) async => const Ok(_jane));
      when(() => techRepo.logout()).thenAnswer((_) async {});
      final c = make([backgroundSchedulerProvider.overrideWithValue(scheduler)])
        ..listen(backgroundSyncForRoleProvider, (_, _) {});
      await settle(c);
      expect(scheduler.calls, ['register']);
      await c.read(authControllerProvider.notifier).logout();
      await c.read(authControllerProvider.notifier).loginCustomer(login: 'x', password: 'y');
      await settle(c);
      expect(scheduler.calls, ['register', 'cancel']); // signing in as a customer cancels nothing twice
    });
  });
}
