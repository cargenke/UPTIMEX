import 'package:flutter/foundation.dart';

/// Typed failures returned by repositories. The UI turns them into friendly,
/// localised text (see `failure_messages.dart`); technical detail stays in
/// [debugMessage] and is only logged in debug builds.
@immutable
sealed class Failure implements Exception {
  const Failure({this.serverMessage, this.debugMessage, this.code});

  /// Message from the API body, if it sent a human-readable one.
  final String? serverMessage;
  final String? debugMessage;

  /// Machine-readable reason from the body (`code`), for the app to branch on.
  /// Sent by the customer API (e.g. `billing_choice_required`, `locked`); the
  /// technician API sends none.
  final String? code;

  @override
  String toString() => '${objectRuntimeType(this, 'Failure')}(${debugMessage ?? serverMessage ?? ''})';
}

enum NetworkIssue { noConnection, timeout, badCertificate }

/// No connection, timeout or TLS problem. The action can be retried or queued.
final class NetworkFailure extends Failure {
  const NetworkFailure(this.issue, {super.debugMessage});
  final NetworkIssue issue;
}

/// 401: missing, expired or revoked token (e.g. logout-all on another device).
final class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure({super.serverMessage, super.debugMessage, super.code});
}

/// 422 with per-field errors (Laravel): `{ "message": "...", "errors": { "field": ["..."] } }`,
/// confirmed by both APIs' docs. The customer API may send a `code` instead of, or with, `errors`.
final class ValidationFailure extends Failure {
  const ValidationFailure({
    this.fieldErrors = const {},
    super.serverMessage,
    super.debugMessage,
    super.code,
  });

  final Map<String, List<String>> fieldErrors;

  String? firstErrorFor(String field) {
    final errors = fieldErrors[field];
    return (errors == null || errors.isEmpty) ? null : errors.first;
  }
}

/// 409: the server rejected a state change (job completed or taken back), or
/// (customer API) something was already done, e.g. feedback given.
final class ConflictFailure extends Failure {
  const ConflictFailure({super.serverMessage, super.debugMessage, super.code});
}

/// 403, 404, 429 and 5xx.
final class ServerFailure extends Failure {
  const ServerFailure({
    this.statusCode,
    super.serverMessage,
    super.debugMessage,
    super.code,
  });
  final int? statusCode;

  bool get isForbidden => statusCode == 403;
  bool get isNotFound => statusCode == 404;
}

/// Anything else, including malformed response data.
final class UnknownFailure extends Failure {
  const UnknownFailure({super.debugMessage});
}
