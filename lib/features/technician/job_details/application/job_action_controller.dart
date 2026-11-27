import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show NotifierProviderFamily;
import 'package:uptimex/data/sync/sync_engine.dart';
import 'package:uptimex/domain/job_lifecycle.dart';
import 'package:uptimex/domain/sync/payloads.dart';
import 'package:uptimex/domain/sync/sync_models.dart';
import 'package:uptimex/features/technician/sync/application/sync_service.dart';

/// Sends one lifecycle action for one job through the sync queue. The state is
/// the action being sent, or null when idle; the UI disables every action button
/// while it's set, so there is no double-submit.
class JobActionController extends Notifier<JobAction?> {
  JobActionController(this.jobId);

  final String jobId;

  @override
  JobAction? build() => null;

  /// [reason] is required for pause. Offline, the action is saved on the phone
  /// (Queued) and the job shows it at once.
  Future<WriteOutcome?> run(JobAction action, {String? reason, String? jobNumber}) async {
    if (state != null) return null;
    final kind = switch (action) {
      JobAction.start => MutationKind.start,
      JobAction.pause => MutationKind.pause,
      JobAction.resume => MutationKind.resume,
      // The completion wizard sends POST /complete.
      JobAction.complete => throw UnsupportedError('Complete is sent by the completion wizard'),
    };
    state = action;
    final outcome = await ref.read(syncEngineProvider).submit(kind, jobId, {
      Payload.jobNumber: ?jobNumber,
      if (action == JobAction.pause) Payload.reason: reason ?? '',
    });
    if (ref.mounted) state = null;
    return outcome;
  }
}

final NotifierProviderFamily<JobActionController, JobAction?, String> jobActionProvider =
    NotifierProvider.family<JobActionController, JobAction?, String>(JobActionController.new);
