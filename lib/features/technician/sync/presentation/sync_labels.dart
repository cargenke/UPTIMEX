import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uptimex/core/utils/json_read.dart';
import 'package:uptimex/domain/entities/job.dart';
import 'package:uptimex/domain/repositories/jobs_repository.dart';
import 'package:uptimex/domain/sync/payloads.dart';
import 'package:uptimex/domain/sync/sync_models.dart';
import 'package:uptimex/features/technician/jobs/application/jobs_providers.dart';
import 'package:uptimex/features/technician/parts/presentation/parts_section.dart';
import 'package:uptimex/l10n/app_localizations.dart';

/// The job's number for labels: from the queued change, else the active list, else `#id`.
String jobLabel(WidgetRef ref, String jobId, {Map<String, Object?>? payload}) {
  if (asString(payload?[Payload.jobNumber]) case final n?) return n;
  // Only the active list: it's always loaded (reading history would fetch it).
  for (final j in ref.read(jobsListProvider(JobFilter.active)).value?.items ?? const <Job>[]) {
    if (j.id == jobId && j.number != null) return j.number!;
  }
  return '#$jobId';
}

/// "Pause: Waiting for parts", "Add part Drive belt × 2" ...
String describeChange(AppLocalizations l10n, OutboxItem i) {
  final p = i.payload;
  final name = asString(p[Payload.name]) ?? asString(p[Payload.code]) ?? l10n.unnamedPart;
  return switch (i.kind) {
    MutationKind.start => l10n.mutStart,
    MutationKind.pause => l10n.mutPause(asString(p[Payload.reason]) ?? ''),
    MutationKind.resume => l10n.mutResume,
    MutationKind.saveReport => l10n.mutSaveReport,
    MutationKind.addPart => l10n.mutAddPart(name, formatQuantity(asDouble(p[Payload.quantity]) ?? 1)),
    MutationKind.removePart => l10n.mutRemovePart(name),
    MutationKind.complete => l10n.mutComplete,
  };
}

/// The server's reason for a rejection, or a plain fallback with its status code.
String? rejectionText(AppLocalizations l10n, {String? error, int? httpStatus}) {
  if (error != null && error.trim().isNotEmpty && !error.startsWith('POST ') && !error.startsWith('PUT ')) {
    return error;
  }
  return httpStatus == null ? null : l10n.errorWithStatus(httpStatus);
}
