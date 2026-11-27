import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:uptimex/core/storage/token_storage.dart';

/// `RequestOptions.extra` keys.
abstract final class RequestExtra {
  /// Set to false on requests that must not carry a token (login).
  static const auth = 'uptimex.auth';
  static const retryCount = 'uptimex.retry_count';
}

/// Adds `Authorization: Bearer <token>` and reports 401s on authenticated
/// requests, so the app can show "Your session expired".
class AuthInterceptor extends Interceptor {
  AuthInterceptor({required this.tokenStorage, required this.onUnauthorized});

  final TokenStorage tokenStorage;
  final void Function() onUnauthorized;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (options.extra[RequestExtra.auth] != false) {
      final token = await tokenStorage.read();
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final isAuthenticated = err.requestOptions.extra[RequestExtra.auth] != false;
    if (err.response?.statusCode == 401 && isAuthenticated) {
      onUnauthorized();
    }
    handler.next(err);
  }
}

/// Retries idempotent requests (GET/HEAD) on timeouts, connection errors and
/// 502/503/504, with exponential backoff. Write calls are never retried here:
/// the offline mutation queue (Phase 6) owns that, to avoid duplicates.
class RetryInterceptor extends Interceptor {
  RetryInterceptor({
    required this.dio,
    this.maxRetries = 2,
    this.baseDelay = const Duration(milliseconds: 600),
    Future<void> Function(Duration)? sleep,
  }) : _sleep = sleep ?? Future<void>.delayed;

  final Dio dio;
  final int maxRetries;
  final Duration baseDelay;
  final Future<void> Function(Duration) _sleep;

  static const _retryableStatus = {502, 503, 504};

  bool _shouldRetry(DioException err) {
    final method = err.requestOptions.method.toUpperCase();
    if (method != 'GET' && method != 'HEAD') return false;
    return switch (err.type) {
      DioExceptionType.connectionTimeout || DioExceptionType.receiveTimeout || DioExceptionType.connectionError => true,
      DioExceptionType.badResponse => _retryableStatus.contains(
        err.response?.statusCode,
      ),
      _ => false,
    };
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final attempt = (err.requestOptions.extra[RequestExtra.retryCount] as int?) ?? 0;
    if (!_shouldRetry(err) || attempt >= maxRetries) {
      return handler.next(err);
    }
    final jitter = math.Random().nextInt(250);
    await _sleep(
      baseDelay * math.pow(2, attempt) + Duration(milliseconds: jitter),
    );
    final options = err.requestOptions..extra[RequestExtra.retryCount] = attempt + 1;
    try {
      handler.resolve(await dio.fetch<dynamic>(options));
    } on DioException catch (e) {
      handler.next(e);
    }
  }
}

/// Debug-only request logging with secrets redacted. Never added in release builds.
class RedactingLogInterceptor extends Interceptor {
  static const _redactedHeaders = {'authorization', 'cookie', 'set-cookie'};
  static const _redactedFields = {'password', 'token', 'signature', 'images'};

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final headers = {
      for (final e in options.headers.entries) e.key: _redactedHeaders.contains(e.key.toLowerCase()) ? '***' : e.value,
    };
    debugPrint(
      '→ ${options.method} ${options.uri} $headers ${_body(options.data)}',
    );
    handler.next(options);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    debugPrint(
      '← ${response.statusCode} ${response.requestOptions.method} ${response.requestOptions.uri}',
    );
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    debugPrint(
      '✕ ${err.response?.statusCode ?? err.type.name} ${err.requestOptions.method} '
      '${err.requestOptions.uri} ${_body(err.response?.data)}',
    );
    handler.next(err);
  }

  String _body(Object? data) {
    if (data == null) return '';
    if (data is FormData) return '[multipart ${data.fields.length} fields, ${data.files.length} files]';
    if (data is Map) {
      final redacted = {
        for (final e in data.entries) e.key: _redactedFields.contains('${e.key}'.toLowerCase()) ? '***' : e.value,
      };
      String text;
      try {
        text = jsonEncode(redacted);
      } on Object {
        text = '$redacted';
      }
      return text.length > 800 ? '${text.substring(0, 800)}…' : text;
    }
    final text = '$data';
    return text.length > 800 ? '${text.substring(0, 800)}…' : text;
  }
}
