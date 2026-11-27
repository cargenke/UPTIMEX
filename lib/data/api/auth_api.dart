import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uptimex/core/network/dio_client.dart';
import 'package:uptimex/core/network/interceptors.dart';
import 'package:uptimex/data/dto/login_response_dto.dart';
import 'package:uptimex/data/dto/user_dto.dart';

/// Thin HTTP layer for the auth endpoints. Throws DioException; the repository
/// maps errors into Failures.
class AuthApi {
  AuthApi(this._dio);
  final Dio _dio;

  Future<LoginResponseDto> login({
    required String email,
    required String password,
    required String deviceName,
  }) async {
    final res = await _dio.post<dynamic>(
      '/auth/login',
      data: {'email': email, 'password': password, 'device_name': deviceName},
      options: Options(extra: {RequestExtra.auth: false}),
    );
    return LoginResponseDto.fromBody(res.data);
  }

  Future<UserDto?> me() async {
    final res = await _dio.get<dynamic>('/me');
    return userDtoFromBody(res.data);
  }

  Future<void> logout() => _dio.post<dynamic>('/auth/logout');

  Future<void> logoutAll() => _dio.post<dynamic>('/auth/logout-all');
}

final authApiProvider = Provider<AuthApi>(
  (ref) => AuthApi(ref.watch(dioProvider)),
);
