import 'package:dio/dio.dart';
import 'package:uptimex/core/errors/failure.dart';
import 'package:uptimex/core/errors/result.dart';

/// Maps any error thrown while talking to the API into a typed [Failure].
Failure mapError(Object error, [StackTrace? stackTrace]) {
  if (error is DioException) return mapDioException(error);
  if (error is Failure) return error;
  // FormatException / TypeError here usually means the response shape changed.
  return UnknownFailure(debugMessage: '$error');
}

Failure mapDioException(DioException e) {
  final debug = '${e.requestOptions.method} ${e.requestOptions.path}: ${e.type} ${e.message ?? ''}';
  switch (e.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
    case DioExceptionType.transformTimeout:
      return NetworkFailure(NetworkIssue.timeout, debugMessage: debug);
    case DioExceptionType.connectionError:
      return NetworkFailure(NetworkIssue.noConnection, debugMessage: debug);
    case DioExceptionType.badCertificate:
      return NetworkFailure(NetworkIssue.badCertificate, debugMessage: debug);
    case DioExceptionType.cancel:
      return UnknownFailure(debugMessage: debug);
    case DioExceptionType.badResponse:
      return mapStatus(e.response?.statusCode, e.response?.data, debug: debug);
    case DioExceptionType.unknown:
      // dio reports some socket errors as `unknown` with a SocketException inside.
      final inner = e.error?.toString() ?? '';
      if (inner.contains('SocketException') || inner.contains('HandshakeException')) {
        return NetworkFailure(NetworkIssue.noConnection, debugMessage: debug);
      }
      return UnknownFailure(debugMessage: debug);
  }
}

Failure mapStatus(int? status, Object? body, {String? debug}) {
  final message = _readMessage(body);
  final code = _readCode(body);
  return switch (status) {
    401 => UnauthorizedFailure(serverMessage: message, debugMessage: debug, code: code),
    409 => ConflictFailure(serverMessage: message, debugMessage: debug, code: code),
    422 => ValidationFailure(
      fieldErrors: readFieldErrors(body),
      serverMessage: message,
      debugMessage: debug,
      code: code,
    ),
    final int s when s >= 400 => ServerFailure(
      statusCode: s,
      // A 5xx body is the server's internals (stack traces, SQL errors), never user
      // text: the UI shows its own "server problem" message instead.
      serverMessage: s >= 500 ? null : message,
      debugMessage: debug,
      code: code,
    ),
    _ => UnknownFailure(debugMessage: debug ?? 'Unexpected status $status'),
  };
}

/// `{ "code": "billing_choice_required", ... }` (customer API). Null when absent.
String? _readCode(Object? body) {
  if (body is! Map) return null;
  final c = body['code'];
  return c is String && c.trim().isNotEmpty ? c.trim() : null;
}

/// Reads Laravel-style `{ "errors": { "field": ["msg", ...] } }`. Tolerates a
/// single string instead of a list.
Map<String, List<String>> readFieldErrors(Object? body) {
  if (body is! Map) return const {};
  final errors = body['errors'];
  if (errors is! Map) return const {};
  final result = <String, List<String>>{};
  errors.forEach((key, value) {
    final list = switch (value) {
      final List<dynamic> l => l.map((e) => '$e').where((s) => s.isNotEmpty).toList(),
      final String s when s.isNotEmpty => [s],
      _ => const <String>[],
    };
    if (list.isNotEmpty) result['$key'] = list;
  });
  return result;
}

String? _readMessage(Object? body) {
  if (body is Map) {
    final m = body['message'] ?? body['error'];
    if (m is String && m.trim().isNotEmpty) return m.trim();
  }
  return null;
}

/// Runs [action] and converts any thrown error into an [Err].
Future<Result<T>> guard<T>(Future<T> Function() action) async {
  try {
    return Ok(await action());
  } on Object catch (e, st) {
    return Err(mapError(e, st));
  }
}
