import 'package:uptimex/core/errors/failure.dart';
import 'package:uptimex/l10n/app_localizations.dart';

extension FailureMessage on Failure {
  /// Friendly, localised text for the UI. Technical detail is never shown.
  String message(AppLocalizations l10n) => switch (this) {
    NetworkFailure(issue: NetworkIssue.noConnection) => l10n.errorNoConnection,
    NetworkFailure(issue: NetworkIssue.timeout) => l10n.errorTimeout,
    NetworkFailure(issue: NetworkIssue.badCertificate) => l10n.errorBadCertificate,
    UnauthorizedFailure() => l10n.errorUnauthorized,
    // A 422 that carries a readable server message (e.g. "Job already completed") is
    // more useful than the generic text.
    ValidationFailure(:final serverMessage) => serverMessage ?? l10n.errorValidation,
    // e.g. "Can't start the job: the job is In Progress." (confirmed on hive-test).
    ConflictFailure(:final serverMessage) => serverMessage ?? l10n.errorConflict,
    final ServerFailure f when f.isForbidden => l10n.errorForbidden,
    final ServerFailure f when f.isNotFound => l10n.errorNotFound,
    ServerFailure() => l10n.errorServer,
    UnknownFailure() => l10n.errorUnknown,
  };
}
