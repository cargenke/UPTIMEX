import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:uptimex/core/errors/failure_messages.dart';
import 'package:uptimex/core/theme/app_tokens.dart';
import 'package:uptimex/core/utils/clock.dart';
import 'package:uptimex/core/widgets/primary_button.dart';
import 'package:uptimex/data/sync/sync_engine.dart';
import 'package:uptimex/domain/entities/job.dart';
import 'package:uptimex/domain/job_lifecycle.dart';
import 'package:uptimex/domain/repositories/jobs_repository.dart';
import 'package:uptimex/features/technician/job_details/application/job_action_controller.dart';
import 'package:uptimex/features/technician/jobs/application/jobs_providers.dart';
import 'package:uptimex/l10n/app_localizations.dart';
import 'package:uptimex/router.dart';

/// Longest pause reason the app sends. TODO(verify) the server's limit (255 assumed).
const kPauseReasonMaxLength = 255;

/// Runs a lifecycle action with its client-side checks, used by the job detail
/// bottom bar and the Today hero card:
/// - start/resume: blocked while another job is in progress; start warns if the
///   job is scheduled for another day.
/// - pause: asks for a reason first.
/// Then it queues the action (sent at once when online) and shows the outcome.
Future<void> performJobAction(
  BuildContext context,
  WidgetRef ref, {
  required Job job,
  required JobAction action,
}) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  void say(String text) => messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));

  if (ref.read(jobActionProvider(job.id)) != null) return; // already sending

  String? reason;
  switch (action) {
    case JobAction.complete:
      unawaited(context.push(AppRoutes.jobComplete(job.id)));
      return;
    case JobAction.start || JobAction.resume:
      // The list with unsent changes applied: a job started offline counts as in progress.
      final active = ref.read(jobsListViewProvider(JobFilter.active)).value?.items ?? const <Job>[];
      final check = checkStart(
        job,
        active,
        ref.read(clockProvider)(),
        checkDay: action == JobAction.start,
      );
      if (check.otherInProgress case final other?) {
        await _showOtherInProgress(context, other);
        return;
      }
      if (check.otherDay case final day?) {
        final go = await _confirmOtherDay(context, day);
        if (go != true || !context.mounted) return;
      }
    case JobAction.pause:
      reason = await showPauseReasonSheet(context);
      if (reason == null) return;
  }

  final outcome = await ref.read(jobActionProvider(job.id).notifier).run(action, reason: reason, jobNumber: job.number);
  switch (outcome) {
    case null:
      return;
    case Sent():
      say(switch (action) {
        JobAction.start => l10n.jobStarted,
        JobAction.pause => l10n.jobPaused,
        _ => l10n.jobResumed,
      });
    case Queued():
      say(l10n.savedOnPhone);
    case Rejected(:final failure):
      say(failure.message(l10n));
  }
}

Future<void> _showOtherInProgress(BuildContext context, Job other) {
  final l10n = AppLocalizations.of(context);
  final number = other.number ?? other.customerName ?? '#${other.id}';
  return showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      key: const Key('lifecycle.otherInProgress'),
      title: Text(l10n.otherJobInProgressTitle),
      content: Text(l10n.otherJobInProgressDetail(number)),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: Text(l10n.close),
        ),
        TextButton(
          onPressed: () {
            Navigator.of(dialogContext).pop();
            unawaited(context.push(AppRoutes.job(other.id)));
          },
          child: Text(l10n.openOtherJob(number)),
        ),
      ],
    ),
  );
}

Future<bool?> _confirmOtherDay(BuildContext context, DateTime day) {
  final l10n = AppLocalizations.of(context);
  return showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      key: const Key('lifecycle.otherDay'),
      title: Text(l10n.otherDayTitle),
      content: Text(l10n.otherDayDetail(DateFormat('EEEE d MMMM').format(day))),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: Text(l10n.cancel),
        ),
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: Text(l10n.startAnyway),
        ),
      ],
    ),
  );
}

/// Asks why the job is being paused. Returns the trimmed reason, or null if dismissed.
Future<String?> showPauseReasonSheet(BuildContext context) => showModalBottomSheet<String>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  showDragHandle: true,
  builder: (_) => const PauseReasonSheet(),
);

class PauseReasonSheet extends StatefulWidget {
  const PauseReasonSheet({super.key});

  @override
  State<PauseReasonSheet> createState() => _PauseReasonSheetState();
}

class _PauseReasonSheetState extends State<PauseReasonSheet> {
  final _controller = TextEditingController();
  bool _showError = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _pick(String reason) => setState(() {
    _controller
      ..text = reason
      ..selection = TextSelection.collapsed(offset: reason.length);
    _showError = false;
  });

  void _submit() {
    final reason = _controller.text.trim();
    if (reason.isEmpty) {
      setState(() => _showError = true);
      return;
    }
    Navigator.of(context).pop(reason);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final presets = [
      l10n.reasonWaitingParts,
      l10n.reasonWaitingCustomer,
      l10n.reasonBreak,
      l10n.reasonEndOfDay,
    ];

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            0,
            AppSpacing.lg,
            AppSpacing.lg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: Text(
                  l10n.pauseSheetTitle,
                  style: theme.textTheme.titleLarge,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(l10n.pauseSheetDetail, style: theme.textTheme.bodyMedium),
              const SizedBox(height: AppSpacing.lg),
              ValueListenableBuilder(
                valueListenable: _controller,
                builder: (context, value, _) => Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    for (final p in presets)
                      ChoiceChip(
                        label: Text(p),
                        selected: value.text.trim() == p,
                        onSelected: (_) => _pick(p),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              TextField(
                key: const Key('pause.reason'),
                controller: _controller,
                maxLength: kPauseReasonMaxLength,
                minLines: 1,
                maxLines: 3,
                textCapitalization: TextCapitalization.sentences,
                onChanged: (_) {
                  if (_showError) setState(() => _showError = false);
                },
                decoration: InputDecoration(
                  labelText: l10n.pauseReasonLabel,
                  errorText: _showError ? l10n.pauseReasonRequired : null,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              PrimaryButton(
                key: const Key('pause.submit'),
                label: l10n.pauseJob,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
