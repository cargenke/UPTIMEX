import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show NotifierProviderFamily;
import 'package:uptimex/core/errors/failure.dart';
import 'package:uptimex/core/utils/clock.dart';
import 'package:uptimex/data/local/drift_local_store.dart';
import 'package:uptimex/data/sync/sync_engine.dart';
import 'package:uptimex/domain/completion_rules.dart';
import 'package:uptimex/domain/entities/job_detail.dart';
import 'package:uptimex/domain/entities/report.dart';
import 'package:uptimex/domain/job_lifecycle.dart';
import 'package:uptimex/domain/sync/payloads.dart';
import 'package:uptimex/domain/sync/sync_models.dart';
import 'package:uptimex/features/technician/signature/application/signature_draft.dart';
import 'package:uptimex/features/technician/sync/application/sync_providers.dart';
import 'package:uptimex/features/technician/sync/application/sync_service.dart';

/// How long after the last edit the draft is saved to the server.
final reportAutosaveDelayProvider = Provider<Duration>((ref) => const Duration(milliseconds: 1500));

enum DraftSaveStatus {
  idle,
  saving,
  saved,

  /// Offline: in the queue on the phone; it syncs later.
  queued,

  /// The server refused it (see the Sync screen).
  failed,
}

@immutable
class CompletionState {
  const CompletionState({
    this.draft,
    this.prefilledFromTimer = false,
    this.dirty = false,
    this.saveStatus = DraftSaveStatus.idle,
    this.submitting = false,
    this.serverIssues = const [],
    this.completed = false,
    this.completedOffline = false,
  });

  /// Null until the wizard opens the job for the first time.
  final ReportDraft? draft;

  /// Work/break minutes came from the work timer, not the server.
  final bool prefilledFromTimer;

  /// Changed since the last save to the server (or the queue).
  final bool dirty;
  final DraftSaveStatus saveStatus;
  final bool submitting;

  /// Field errors from a 422 on /complete.
  final List<CompletionIssue> serverIssues;
  final bool completed;

  /// Completed with no signal: in the queue, sent when the server is reachable.
  final bool completedOffline;

  CompletionState copyWith({
    ReportDraft? draft,
    bool? prefilledFromTimer,
    bool? dirty,
    DraftSaveStatus? saveStatus,
    bool? submitting,
    List<CompletionIssue>? serverIssues,
  }) => CompletionState(
    draft: draft ?? this.draft,
    prefilledFromTimer: prefilledFromTimer ?? this.prefilledFromTimer,
    dirty: dirty ?? this.dirty,
    saveStatus: saveStatus ?? this.saveStatus,
    submitting: submitting ?? this.submitting,
    serverIssues: serverIssues ?? this.serverIssues,
    completed: completed,
    completedOffline: completedOffline,
  );
}

/// The completion report for one job.
///
/// - The draft is kept on the phone (every edit) so it survives leaving the
///   wizard and restarting the app.
/// - Edits autosave to PUT /report through the sync queue (debounced, plus on
///   step changes and on leaving), one queued save per job (latest wins).
/// - Submit sends POST /complete through the queue; offline, the job shows as
///   completed at once and completes on the server when the signal returns.
class CompletionController extends Notifier<CompletionState> {
  CompletionController(this.jobId);

  final String jobId;
  Timer? _autosave;
  bool _canSave = false;
  bool _loading = false;
  String? _jobNumber;

  String? get _user => ref.read(currentUserKeyProvider);

  @override
  CompletionState build() {
    ref.onDispose(() => _autosave?.cancel());
    return const CompletionState();
  }

  /// Creates the draft the first time: the one saved on this phone if any, else
  /// the server's report with work and break minutes pre-filled from the work
  /// timer. Later calls only refresh whether saving is allowed.
  Future<void> ensureDraft(JobDetail detail, {required DateTime now}) async {
    _canSave = detail.actions.canSaveReport;
    _jobNumber = detail.job.number;
    if (state.draft != null || _loading) return;
    _loading = true;
    try {
      final user = _user;
      final local = user == null
          ? null
          : await ref.read(localStoreProvider).readDraft(user, DraftEntry.reportKey(jobId));
      if (!ref.mounted || state.draft != null) return;
      if (local != null) {
        // Drafts kept from before the sub job / location fields existed get them from the server.
        state = state.copyWith(draft: _withWorkDefaults(reportDraftFromMap(_decode(local.json)), detail));
        return;
      }
      final r = detail.report;
      final clock = WorkClock.from(detail);
      // Only a plausible timer value is used (a job left running for days isn't).
      int? fromTimer(Duration d) => clock.hasAny && d.inMinutes <= kMaxFieldMinutes ? d.inMinutes : null;
      final work = r.workMinutes ?? fromTimer(clock.workAt(now));
      final breaks = r.breakMinutes ?? (work == null ? null : fromTimer(clock.pausedAt(now)));
      state = state.copyWith(
        prefilledFromTimer: (r.workMinutes == null && work != null) || (r.breakMinutes == null && breaks != null),
        draft: _withWorkDefaults(
          ReportDraft(
            technicianNotes: r.technicianNotes ?? '',
            technicianRecommendation: r.technicianRecommendation ?? '',
            customerComments: r.customerComments ?? '',
            travelMinutes: r.travelMinutes,
            workMinutes: work,
            breakMinutes: breaks,
            answers: {
              for (final f in detail.reportFields)
                if (f.initialValue != null) f.key: f.initialValue,
            },
            workLatitude: r.workLatitude,
            workLongitude: r.workLongitude,
          ),
          detail,
        ),
      );
    } finally {
      _loading = false;
    }
  }

  /// Fills a blank sub job and work location: the server's saved value first, then
  /// (location only) the site suggestion. A sub job is preselected when it is the
  /// only option. A choice that is no longer offered is cleared.
  static ReportDraft _withWorkDefaults(ReportDraft d, JobDetail detail) {
    final r = detail.report;
    final ids = detail.subJobOptions.map((o) => o.id).toSet();
    var subJob = d.subJobId ?? r.subJobId;
    if (subJob != null && ids.isNotEmpty && !ids.contains(subJob)) subJob = null;
    if (subJob == null && ids.length == 1) subJob = ids.first;
    final location = d.workLocation.trim().isNotEmpty
        ? d.workLocation
        : (r.workLocation ?? detail.workLocationSuggestion ?? '');
    return d.copyWith(subJobId: subJob, workLocation: location);
  }

  static Object? _decode(String s) {
    try {
      return jsonDecode(s);
    } on FormatException {
      return null;
    }
  }

  /// Applies an edit, keeps it on the phone, and schedules an autosave.
  void edit(ReportDraft Function(ReportDraft) change) {
    final d = state.draft;
    if (d == null || state.submitting) return;
    final next = change(d);
    state = state.copyWith(draft: next, dirty: true);
    unawaited(_keepLocal(next));
    _scheduleSave();
  }

  Future<void> _keepLocal(ReportDraft d) async {
    final user = _user;
    if (user == null) return;
    await ref
        .read(localStoreProvider)
        .writeDraft(
          DraftEntry(
            userId: user,
            key: DraftEntry.reportKey(jobId),
            jobId: jobId,
            json: jsonEncode(reportDraftToMap(d)),
            updatedAt: ref.read(clockProvider)(),
          ),
        );
  }

  void _scheduleSave() {
    if (!_canSave) return;
    _autosave?.cancel();
    _autosave = Timer(ref.read(reportAutosaveDelayProvider), () => unawaited(flush()));
  }

  /// Saves now if there are unsaved edits (on leaving a step or the wizard).
  Future<void> flush() async {
    _autosave?.cancel();
    final d = state.draft;
    if (!_canSave || d == null || !state.dirty || state.submitting || state.saveStatus == DraftSaveStatus.saving) {
      return;
    }
    state = state.copyWith(saveStatus: DraftSaveStatus.saving, dirty: false);
    final outcome = await ref.read(syncEngineProvider).submit(MutationKind.saveReport, jobId, {
      Payload.jobNumber: ?_jobNumber,
      Payload.report: reportDraftToMap(d),
    });
    if (!ref.mounted) return;
    // Edits made while saving set `dirty` again; they're saved by the next timer.
    state = state.copyWith(
      saveStatus: switch (outcome) {
        Sent() => DraftSaveStatus.saved,
        Queued() => DraftSaveStatus.queued,
        Rejected() => DraftSaveStatus.failed,
      },
    );
    if (state.dirty) _scheduleSave();
  }

  /// Sends POST /complete through the queue. The caller validates first
  /// (see `validateCompletion`).
  Future<WriteOutcome?> submit({SignatureDraft? signature}) async {
    final d = state.draft;
    if (d == null || state.submitting) return null;
    _autosave?.cancel();
    state = state.copyWith(submitting: true, serverIssues: const []);
    final outcome = await ref.read(syncEngineProvider).submit(MutationKind.complete, jobId, {
      Payload.jobNumber: ?_jobNumber,
      Payload.report: reportDraftToMap(d),
      Payload.signature: ?signature?.dataUri,
    });
    if (!ref.mounted) return outcome;

    switch (outcome) {
      case Sent() || Queued():
        // The queue holds everything now; the local drafts aren't needed.
        ref.read(signatureDraftProvider(jobId).notifier).discard();
        final user = _user;
        if (user != null) await ref.read(localStoreProvider).removeDraft(user, DraftEntry.reportKey(jobId));
        if (!ref.mounted) return outcome;
        state = CompletionState(completed: true, completedOffline: outcome is Queued);
      case Rejected(:final failure):
        state = state.copyWith(
          submitting: false,
          serverIssues: failure is ValidationFailure ? issuesFromServer(failure.fieldErrors) : const [],
        );
    }
    return outcome;
  }
}

final NotifierProviderFamily<CompletionController, CompletionState, String> completionProvider =
    NotifierProvider.family<CompletionController, CompletionState, String>(CompletionController.new);
