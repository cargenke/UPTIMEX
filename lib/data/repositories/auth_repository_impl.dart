import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uptimex/core/errors/failure.dart';
import 'package:uptimex/core/errors/result.dart';
import 'package:uptimex/core/network/error_mapper.dart';
import 'package:uptimex/core/storage/token_storage.dart';
import 'package:uptimex/core/utils/device_name.dart';
import 'package:uptimex/core/utils/json_read.dart';
import 'package:uptimex/data/api/auth_api.dart';
import 'package:uptimex/data/local/drift_local_store.dart';
import 'package:uptimex/data/local/local_store.dart';
import 'package:uptimex/domain/entities/user.dart';
import 'package:uptimex/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required AuthApi authApi,
    required TokenStorage tokenStorage,
    required DeviceNameResolver resolveDeviceName,
    this._store,
  }) : _api = authApi,
       _tokens = tokenStorage,
       _deviceName = resolveDeviceName;

  final AuthApi _api;
  final TokenStorage _tokens;
  final DeviceNameResolver _deviceName;
  final LocalStore? _store;

  static const _profileKey = 'profile';

  /// Keeps the profile on the phone so an offline launch shows the real name.
  Future<User> _remember(User u) async {
    try {
      await _store?.writeSetting(
        _profileKey,
        jsonEncode({
          'id': u.id,
          'name': u.name,
          'technician_id': u.technicianId,
          'email': u.email,
          'phone': u.phone,
          'employee_code': u.employeeCode,
          'service_area': u.serviceArea,
          'workday_start': u.workdayStart,
          'workday_end': u.workdayEnd,
        }),
      );
    } on Object {
      // Best effort.
    }
    return u;
  }

  Future<void> _forget() async {
    try {
      await _store?.writeSetting(_profileKey, '');
    } on Object {
      // Best effort.
    }
  }

  @override
  Future<User?> cachedUser() async {
    try {
      final raw = await _store?.readSetting(_profileKey);
      if (raw == null || raw.isEmpty) return null;
      final m = asMap(jsonDecode(raw));
      if (m == null) return null;
      return User(
        id: asId(m['id']),
        name: asString(m['name']) ?? '',
        technicianId: asString(m['technician_id']),
        email: asString(m['email']),
        phone: asString(m['phone']),
        employeeCode: asString(m['employee_code']),
        serviceArea: asString(m['service_area']),
        workdayStart: asString(m['workday_start']),
        workdayEnd: asString(m['workday_end']),
      );
    } on Object {
      return null;
    }
  }

  @override
  Future<bool> hasToken() async {
    final t = await _tokens.read();
    return t != null && t.isNotEmpty;
  }

  @override
  Future<Result<User>> login({
    required String email,
    required String password,
  }) async {
    final loginResult = await guard(
      () async => _api.login(
        email: email.trim(),
        password: password,
        deviceName: await _deviceName(),
      ),
    );
    switch (loginResult) {
      case Err(:final failure):
        return Err(failure);
      case Ok(:final value):
        final token = value.token;
        if (token == null || token.isEmpty) {
          return const Err(
            UnknownFailure(debugMessage: 'Login response had no token'),
          );
        }
        await _tokens.write(token);
        final embedded = value.technician;
        if (embedded != null && embedded.id.isNotEmpty) return Ok(await _remember(embedded.toEntity()));
        // hive-test includes `technician` in the login response. Fall back to /me if not.
        final meResult = await me();
        if (meResult case Err(failure: NetworkFailure())) {
          // Signed in but /me did not load. Continue with a placeholder; the
          // profile loads on the next refresh.
          return Ok(User(id: '', name: '', email: email.trim()));
        }
        if (meResult case Err(:final failure)) {
          await _tokens.clear();
          return Err(failure);
        }
        return meResult;
    }
  }

  @override
  Future<Result<User>> me() async {
    final result = await guard(_api.me);
    return switch (result) {
      Ok(value: final dto?) => Ok(await _remember(dto.toEntity())),
      Ok() => const Err(UnknownFailure(debugMessage: 'Empty /me response')),
      Err(:final failure) => Err(failure),
    };
  }

  @override
  Future<void> logout() async {
    // Best effort: the token is cleared locally even if the call fails (offline).
    await guard(_api.logout);
    await _tokens.clear();
    await _forget();
  }

  @override
  Future<Result<void>> logoutAll() async {
    final result = await guard(_api.logoutAll);
    if (result case Err(failure: final f) when f is! UnauthorizedFailure) {
      // Signing out every device needs the server. Keep this session.
      return Err(f);
    }
    await _tokens.clear();
    await _forget();
    return const Ok(null);
  }

  @override
  Future<void> clearLocalSession() => _tokens.clear();
}

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepositoryImpl(
    authApi: ref.watch(authApiProvider),
    tokenStorage: ref.watch(tokenStorageProvider),
    resolveDeviceName: ref.watch(deviceNameResolverProvider),
    store: ref.watch(localStoreProvider),
  ),
);
