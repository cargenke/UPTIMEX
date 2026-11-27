import 'package:uptimex/core/utils/json_read.dart';
import 'package:uptimex/domain/entities/job.dart';
import 'package:uptimex/domain/entities/job_detail.dart';
import 'package:uptimex/domain/entities/job_media.dart';
import 'package:uptimex/domain/entities/job_status.dart';
import 'package:uptimex/domain/sync/payloads.dart';
import 'package:uptimex/domain/sync/sync_models.dart';

/// Only changes still on their way are shown on top of the server's data. A
/// rejected one (failed or conflict) is not: the banner explains it instead.
Iterable<OutboxItem> _live(Iterable<OutboxItem> items, String jobId) =>
    items.where((i) => i.jobId == jobId && !i.isBlocked).toList()..sort((a, b) => a.seq.compareTo(b.seq));

JobReport _report(Object? raw) {
  final d = reportDraftFromMap(raw);
  String? text(String s) => s.trim().isEmpty ? null : s;
  return JobReport(
    technicianNotes: text(d.technicianNotes),
    technicianRecommendation: text(d.technicianRecommendation),
    customerComments: text(d.customerComments),
    travelMinutes: d.travelMinutes,
    workMinutes: d.workMinutes,
    breakMinutes: d.breakMinutes,
    subJobId: d.subJobId,
    workLocation: text(d.workLocation),
    workLatitude: d.workLatitude,
    workLongitude: d.workLongitude,
  );
}

/// The job as the technician expects to see it: the server's (or cached) copy
/// with the unsent changes applied, so work can continue offline.
JobDetail applyPending(JobDetail detail, Iterable<OutboxItem> outbox) {
  var d = detail;
  for (final i in _live(outbox, detail.job.id)) {
    final at = i.localTimestamp;
    final p = i.payload;
    final keep = d.actions;
    switch (i.kind) {
      case MutationKind.start || MutationKind.resume:
        d = d.copyWith(
          job: d.job.copyWith(status: JobStatus.inProgress),
          startedAt: d.startedAt ?? at,
          timeline: [
            ...d.timeline,
            TimelineEvent(status: 'in_progress', at: at),
          ],
          actions: JobActions(
            canPause: true,
            canSaveReport: true,
            canAddParts: true,
            canAddPhotos: true,
            canComplete: true,
            signatureRequired: keep.signatureRequired,
          ),
        );
      case MutationKind.pause:
        d = d.copyWith(
          job: d.job.copyWith(status: JobStatus.paused),
          pausedAt: at,
          pauseReason: asString(p[Payload.reason]),
          timeline: [
            ...d.timeline,
            TimelineEvent(status: 'paused', at: at, note: asString(p[Payload.reason])),
          ],
          actions: JobActions(
            canResume: true,
            canSaveReport: keep.canSaveReport,
            signatureRequired: keep.signatureRequired,
          ),
        );
      case MutationKind.saveReport:
        d = d.copyWith(report: _report(p[Payload.report]));
      case MutationKind.addPart:
        d = d.copyWith(
          parts: [
            ...d.parts,
            JobPart(
              id: asString(p[Payload.tempId]) ?? i.id,
              productId: asString(p[Payload.productId]),
              name: asString(p[Payload.name]),
              code: asString(p[Payload.code]),
              quantity: asDouble(p[Payload.quantity]) ?? 1,
              unitPrice: asDouble(p[Payload.price]),
            ),
          ],
        );
      case MutationKind.removePart:
        final id = asString(p[Payload.partId]);
        d = d.copyWith(parts: d.parts.where((x) => x.id != id).toList());
      case MutationKind.complete:
        d = d.copyWith(
          job: d.job.copyWith(status: JobStatus.completed),
          completedAt: at,
          report: _report(p[Payload.report]),
          actions: const JobActions(),
        );
    }
  }
  return d;
}

/// The list-item version: only the status changes.
Job applyPendingToJob(Job job, Iterable<OutboxItem> outbox) {
  var status = job.status;
  for (final i in _live(outbox, job.id)) {
    status = switch (i.kind) {
      MutationKind.start || MutationKind.resume => JobStatus.inProgress,
      MutationKind.pause => JobStatus.paused,
      MutationKind.complete => JobStatus.completed,
      _ => status,
    };
  }
  return status == job.status ? job : job.copyWith(status: status, statusLabel: null);
}
