import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uptimex/core/config/app_config.dart';
import 'package:uptimex/core/errors/failure.dart';
import 'package:uptimex/core/network/dio_client.dart';
import 'package:uptimex/core/network/error_mapper.dart';
import 'package:uptimex/core/network/interceptors.dart';
import 'package:uptimex/core/storage/token_storage.dart';
import 'package:uptimex/data/api/auth_api.dart';
import 'package:uptimex/data/repositories/auth_repository_impl.dart';

import '../helpers/helpers.dart';

DioException _bad(int status, [Object? body]) {
  final options = RequestOptions(path: '/x');
  return DioException(
    requestOptions: options,
    type: DioExceptionType.badResponse,
    response: Response<dynamic>(requestOptions: options, statusCode: status, data: body),
  );
}

void main() {
  group('error mapping', () {
    test('422 Laravel body -> ValidationFailure with field errors', () {
      final f = mapDioException(_bad(422, loadFixture('validation_422_guess.json')));
      expect(f, isA<ValidationFailure>());
      final v = f as ValidationFailure;
      expect(v.firstErrorFor('email'), 'The provided credentials are incorrect.');
      expect(v.firstErrorFor('password'), 'Too short'); // single string tolerated
      expect(v.serverMessage, 'The provided credentials are incorrect.');
    });

    test('REAL hive-test 422 (empty login) -> all three field errors', () {
      final v = mapDioException(_bad(422, loadFixture('real/login_422_empty.json'))) as ValidationFailure;
      expect(v.firstErrorFor('email'), 'The email field is required.');
      expect(v.firstErrorFor('password'), 'The password field is required.');
      expect(v.firstErrorFor('device_name'), 'The device name field is required.');
    });

    test('REAL hive-test 401 -> UnauthorizedFailure with server message', () {
      final f = mapDioException(_bad(401, loadFixture('real/unauthorized_401.json')));
      expect(f, isA<UnauthorizedFailure>());
      expect(f.serverMessage, 'Please sign in again.');
    });

    test('status codes', () {
      expect(mapDioException(_bad(401)), isA<UnauthorizedFailure>());
      expect(mapDioException(_bad(409)), isA<ConflictFailure>());
      expect((mapDioException(_bad(403)) as ServerFailure).isForbidden, isTrue);
      expect((mapDioException(_bad(404)) as ServerFailure).isNotFound, isTrue);
      expect((mapDioException(_bad(503)) as ServerFailure).statusCode, 503);
    });

    test('timeouts and connection errors', () {
      final o = RequestOptions(path: '/x');
      expect(
        (mapDioException(DioException(requestOptions: o, type: DioExceptionType.receiveTimeout)) as NetworkFailure)
            .issue,
        NetworkIssue.timeout,
      );
      expect(
        (mapDioException(DioException(requestOptions: o, type: DioExceptionType.connectionError)) as NetworkFailure)
            .issue,
        NetworkIssue.noConnection,
      );
    });

    test('non-Dio errors become UnknownFailure', () {
      expect(mapError(const FormatException('bad json')), isA<UnknownFailure>());
    });
  });

  group('dio client', () {
    late List<void> unauthorizedEvents;

    Dio build(FakeAdapter adapter, {String? token}) {
      unauthorizedEvents = [];
      return createDio(
        config: testConfig,
        tokenStorage: InMemoryTokenStorage(token),
        onUnauthorized: () => unauthorizedEvents.add(null),
        adapter: adapter,
      );
    }

    test('sends Accept json and bearer token on authenticated calls', () async {
      final adapter = FakeAdapter((_) => (status: 200, body: {'ok': true}));
      await build(adapter, token: 'abc').get<dynamic>('/me');
      final req = adapter.requests.single;
      expect(req.headers['Accept'], 'application/json');
      expect(req.headers['Authorization'], 'Bearer abc');
      expect(req.uri.toString(), 'https://api.example.test/v1/me');
    });

    test('login request carries no Authorization header', () async {
      final adapter = FakeAdapter((_) => (status: 200, body: {'token': 't'}));
      await build(adapter, token: 'old').post<dynamic>(
        '/auth/login',
        options: Options(extra: {RequestExtra.auth: false}),
      );
      expect(adapter.requests.single.headers.containsKey('Authorization'), isFalse);
    });

    test('401 on an authenticated call raises a session event; on login it does not', () async {
      final adapter = FakeAdapter((_) => (status: 401, body: {'message': 'Unauthenticated.'}));
      final dio = build(adapter, token: 'abc');
      await expectLater(dio.get<dynamic>('/me'), throwsA(isA<DioException>()));
      expect(unauthorizedEvents, hasLength(1));

      await expectLater(
        dio.post<dynamic>('/auth/login', options: Options(extra: {RequestExtra.auth: false})),
        throwsA(isA<DioException>()),
      );
      expect(unauthorizedEvents, hasLength(1));
    });

    test('REAL wrong-password 401 through AuthRepository: Unauthorized, no session event, no token', () async {
      final tokens = InMemoryTokenStorage();
      final adapter = FakeAdapter((_) => (status: 401, body: loadFixture('real/login_401_wrong_credentials.json')));
      unauthorizedEvents = [];
      final dio = createDio(
        config: testConfig,
        tokenStorage: tokens,
        onUnauthorized: () => unauthorizedEvents.add(null),
        adapter: adapter,
      );
      final repo = AuthRepositoryImpl(
        authApi: AuthApi(dio),
        tokenStorage: tokens,
        resolveDeviceName: () async => 'UptimeX · test',
      );
      final result = await repo.login(email: 'a@b.co', password: 'nope');
      expect(result.failureOrNull, isA<UnauthorizedFailure>());
      expect(result.failureOrNull?.serverMessage, "That email and password don't match.");
      expect(unauthorizedEvents, isEmpty);
      expect(await tokens.read(), isNull);
      final sent = adapter.requests.single.data as Map;
      expect(sent['device_name'], 'UptimeX · test'); // required by the server (real 422)
    });

    test('GET is retried on 503, POST is not', () async {
      var calls = 0;
      final adapter = FakeAdapter((o) {
        calls++;
        if (o.method == 'GET' && calls == 1) return (status: 503, body: null);
        if (o.method == 'POST') return (status: 503, body: null);
        return (status: 200, body: {'ok': true});
      });
      final dio = build(adapter);
      final res = await dio.get<dynamic>('/jobs');
      expect(res.statusCode, 200);
      expect(calls, 2);

      calls = 0;
      await expectLater(dio.post<dynamic>('/jobs/1/start'), throwsA(isA<DioException>()));
      expect(calls, 1);
    });
  });

  group('AppConfig.validate', () {
    test('rejects a prod build pointing at hive-test', () {
      const c = AppConfig(
        flavor: Flavor.prod,
        baseUrl: 'https://hive-test.cargen.org/api/technician/v1',
        enableHttpLogs: false,
      );
      expect(c.validate, throwsStateError);
    });

    test('rejects plain HTTP', () {
      const c = AppConfig(flavor: Flavor.dev, baseUrl: 'http://hive-test.cargen.org', enableHttpLogs: true);
      expect(c.validate, throwsStateError);
    });

    test('accepts dev on hive-test', () {
      const c = AppConfig(
        flavor: Flavor.dev,
        baseUrl: 'https://hive-test.cargen.org/api/technician/v1',
        enableHttpLogs: true,
      );
      expect(c.validate, returnsNormally);
    });
  });
}
