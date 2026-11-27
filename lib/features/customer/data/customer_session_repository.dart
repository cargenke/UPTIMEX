import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uptimex/core/errors/failure.dart';
import 'package:uptimex/core/errors/result.dart';
import 'package:uptimex/core/network/dio_client.dart';
import 'package:uptimex/core/network/error_mapper.dart';
import 'package:uptimex/core/network/interceptors.dart';
import 'package:uptimex/core/storage/token_storage.dart';
import 'package:uptimex/core/utils/device_name.dart';
import 'package:uptimex/core/utils/json_read.dart';
import 'package:uptimex/data/local/drift_local_store.dart';
import 'package:uptimex/data/local/local_store.dart';
import 'package:uptimex/features/customer/domain/customer_account.dart';

/// Customer sign-in, profile and sign-out (`/api/customer/v1`, CUSTOMER_API.md).
/// Tokens are the API's own (`cus_...`, 60 days), not Sanctum: they never open
/// the technician API, and its tokens never open this one.
class CustomerSessionRepository {
  CustomerSessionRepository({
    required this._dio,
    required this._tokens,
    required this._deviceName,
    this._store,
  });

  final Dio _dio;
  final TokenStorage _tokens;
  final DeviceNameResolver _deviceName;
  final LocalStore? _store;

  static const _accountKey = 'customer_account';

  Future<bool> hasToken() async => ((await _tokens.read()) ?? '').isNotEmpty;

  /// POST /auth/login `{login, password, device_name}`. [login] is the email or the
  /// SAP CardCode. Refusals carry a `code` (`invalid_credentials`, `locked`, ...).
  Future<Result<CustomerAccount>> login({required String login, required String password}) => guard(() async {
    final res = await _dio.post<dynamic>(
      '/auth/login',
      data: {'login': login.trim(), 'password': password, 'device_name': await _deviceName()},
      options: Options(extra: {RequestExtra.auth: false}),
    );
    final body = asMap(res.data);
    final token = asString(body?['token']);
    final account = CustomerAccount.fromJson(body?['account']);
    if (token == null || account == null) {
      throw const UnknownFailure(debugMessage: 'Customer login response had no token or account');
    }
    await _tokens.write(token);
    return _remember(account);
  });

  /// POST /auth/forgot-password `{email}`: the portal emails a reset link. The
  /// answer is the same whether or not the account exists (no account probing).
  Future<Result<void>> forgotPassword(String email) => guard(() async {
    await _dio.post<dynamic>(
      '/auth/forgot-password',
      data: {'email': email.trim()},
      options: Options(extra: {RequestExtra.auth: false}),
    );
  });

  /// GET /me: `{account, product_lines, has_equipment, ...}`. Only the account is read here.
  Future<Result<CustomerAccount>> me() => guard(() async {
    final res = await _dio.get<dynamic>('/me');
    final account = CustomerAccount.fromJson(asMap(res.data)?['account']);
    if (account == null) throw const UnknownFailure(debugMessage: 'Customer /me had no account');
    return _remember(account);
  });

  /// Ends this device's token (best effort) and always forgets it here.
  Future<void> logout() async {
    await guard(() => _dio.post<dynamic>('/auth/logout'));
    await clearLocalSession();
  }

  /// POST /auth/logout-all: ends every device's token for this login, then forgets
  /// it here. A 401 means it's already gone, which is fine.
  Future<Result<void>> logoutAll() async {
    final r = await guard(() => _dio.post<dynamic>('/auth/logout-all'));
    if (r case Err(failure: final f) when f is! UnauthorizedFailure) return Err(f);
    await clearLocalSession();
    return const Ok(null);
  }

  /// Clears the token and the cached account without calling the server.
  Future<void> clearLocalSession() async {
    await _tokens.clear();
    try {
      await _store?.writeSetting(_accountKey, '');
    } on Object {
      // Best effort.
    }
  }

  /// The account last seen on this phone, for starting offline.
  Future<CustomerAccount?> cachedAccount() async {
    try {
      final raw = await _store?.readSetting(_accountKey);
      if (raw == null || raw.isEmpty) return null;
      return CustomerAccount.fromJson(jsonDecode(raw));
    } on Object {
      return null;
    }
  }

  Future<CustomerAccount> _remember(CustomerAccount a) async {
    try {
      await _store?.writeSetting(_accountKey, jsonEncode(a.toJson()));
    } on Object {
      // Best effort.
    }
    return a;
  }
}

final customerSessionRepositoryProvider = Provider<CustomerSessionRepository>(
  (ref) => CustomerSessionRepository(
    dio: ref.watch(customerDioProvider),
    tokens: ref.watch(customerTokenStorageProvider),
    deviceName: ref.watch(deviceNameResolverProvider),
    store: ref.watch(localStoreProvider),
  ),
);
