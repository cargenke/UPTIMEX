import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:uptimex/core/theme/app_images.dart';
import 'package:uptimex/core/theme/app_tokens.dart';
import 'package:uptimex/core/theme/theme_extensions.dart';
import 'package:uptimex/core/utils/formatters.dart';
import 'package:uptimex/core/utils/insets.dart';
import 'package:uptimex/core/utils/json_read.dart';
import 'package:uptimex/core/widgets/empty_state.dart';
import 'package:uptimex/core/widgets/photo_header.dart';
import 'package:uptimex/core/widgets/section_card.dart';
import 'package:uptimex/core/widgets/status_banner.dart';
import 'package:uptimex/domain/sync/payloads.dart';
import 'package:uptimex/domain/sync/sync_models.dart';
import 'package:uptimex/features/technician/jobs/presentation/job_format.dart';
import 'package:uptimex/features/technician/sync/application/sync_providers.dart';
import 'package:uptimex/features/technician/sync/application/sync_service.dart';
import 'package:uptimex/features/technician/sync/presentation/sync_banner.dart';
import 'package:uptimex/features/technician/sync/presentation/sync_labels.dart';
import 'package:uptimex/l10n/app_localizations.dart';

/// Everything waiting on this phone: changes, photos, and work recovered after
/// a conflict. Each can be retried or discarded.
class SyncScreen extends ConsumerWidget {
  const SyncScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final s = ref.watch(syncStatusProvider);
    final recovered = [
      for (final d in ref.watch(draftsProvider).value ?? const <DraftEntry>[])
        if (d.isRecovered) d,
    ];
    final engine = ref.read(syncEngineProvider);
    // A job whose earlier change was refused: its later ones wait.
    final heldJobs = {
      for (final c in s.changes)
        if (c.isBlocked) c.jobId,
    };
    final empty = s.changes.isEmpty && s.photos.isEmpty && recovered.isEmpty;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.syncTitle),
        backgroundColor: Colors.transparent,
        shape: const Border(),
        flexibleSpace: const AppBarPhoto(AppImages.todayHeader),
        actions: [
          TextButton.icon(
            key: const Key('sync.now'),
            onPressed: s.running ? null : () => unawaited(engine.syncNow(force: true)),
            icon: s.running
                ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2.4))
                : const Icon(LucideIcons.refreshCw, size: 18),
            label: Text(l10n.syncNow),
          ),
        ],
      ),
      body: PageBackground(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.xl,
          ).withSafeBottom(context),
          children: [
            const SyncBanner(),
            if (s.sessionPaused) ...[
              StatusBanner(tone: BannerTone.danger, icon: LucideIcons.lockKeyhole, title: l10n.sessionPausedSync),
              const SizedBox(height: AppSpacing.md),
            ],
            if (empty)
              EmptyState(icon: LucideIcons.cloudCheck, title: l10n.syncNothing)
            else ...[
              if (s.changes.isNotEmpty) ...[
                SectionCard(
                  title: l10n.syncChanges,
                  icon: LucideIcons.listChecks,
                  children: [
                    for (final c in s.changes)
                      _Row(
                        key: ValueKey('sync.change.${c.id}'),
                        title: '${jobLabel(ref, c.jobId, payload: c.payload)} · ${describeChange(l10n, c)}',
                        state: switch (c.status) {
                          MutationStatus.failed => l10n.stateFailed,
                          MutationStatus.conflict => l10n.stateConflict,
                          MutationStatus.sending => l10n.stateSending,
                          MutationStatus.pending when heldJobs.contains(c.jobId) => l10n.stateHeld,
                          MutationStatus.pending when c.nextAttemptAt != null => l10n.stateRetryAt(
                            AppFormat.time(c.nextAttemptAt!),
                          ),
                          MutationStatus.pending => l10n.stateWaiting,
                        },
                        danger: c.isBlocked,
                        detail: [
                          formatDateTime(c.localTimestamp),
                          if (c.attempts > 0) l10n.attemptsCount(c.attempts),
                          ?rejectionText(l10n, error: c.error, httpStatus: c.httpStatus),
                        ].join(' · '),
                        onRetry: c.isBlocked ? () => unawaited(engine.retry(c.id)) : null,
                        onDiscard: c.status == MutationStatus.sending
                            ? null
                            : () => _discard(context, engine.discard, c.id),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
              ],
              if (s.photos.isNotEmpty) ...[
                SectionCard(
                  title: l10n.syncPhotos,
                  icon: LucideIcons.images,
                  children: [
                    for (final p in s.photos)
                      _Row(
                        key: ValueKey('sync.photo.${p.id}'),
                        title: '${jobLabel(ref, p.jobId)} · ${p.caption ?? l10n.mutPhoto}',
                        state: switch (p.status) {
                          MediaStatus.pending => l10n.photoStateWaiting,
                          MediaStatus.uploading => l10n.photoStateUploading,
                          MediaStatus.failed => l10n.photoStateFailed,
                          MediaStatus.missing => l10n.photoStateMissing,
                        },
                        danger: p.status == MediaStatus.failed || p.status == MediaStatus.missing,
                        detail: [
                          formatDateTime(p.createdAt),
                          if (p.attempts > 0) l10n.attemptsCount(p.attempts),
                          ?rejectionText(l10n, error: p.error),
                        ].join(' · '),
                        onRetry: p.status == MediaStatus.failed ? () => unawaited(engine.retry(p.id)) : null,
                        onDiscard: p.status == MediaStatus.uploading
                            ? null
                            : () => _discard(context, engine.discard, p.id),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
              ],
              if (recovered.isNotEmpty)
                SectionCard(
                  title: l10n.syncRecovered,
                  icon: LucideIcons.archiveRestore,
                  children: [
                    Text(l10n.syncRecoveredHint, style: Theme.of(context).textTheme.bodySmall),
                    const SizedBox(height: AppSpacing.sm),
                    for (final d in recovered)
                      _RecoveredRow(
                        key: ValueKey('sync.recovered.${d.key}'),
                        entry: d,
                        onDelete: () => _discard(context, (_) => engine.deleteRecovered(d), d.key),
                      ),
                  ],
                ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _discard(BuildContext context, Future<void> Function(String) action, String id) async {
    final l10n = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(l10n.discardConfirmTitle),
        content: Text(l10n.discardConfirmBody),
        actions: [
          TextButton(onPressed: () => Navigator.of(c).pop(false), child: Text(l10n.cancel)),
          TextButton(onPressed: () => Navigator.of(c).pop(true), child: Text(l10n.discardAction)),
        ],
      ),
    );
    if (ok ?? false) await action(id);
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.title,
    required this.state,
    required this.detail,
    required this.danger,
    required this.onRetry,
    required this.onDiscard,
    super.key,
  });

  final String title;
  final String state;
  final String detail;
  final bool danger;
  final VoidCallback? onRetry;
  final VoidCallback? onDiscard;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.statusColors;
    final stateColor = danger ? colors.danger.foreground : context.brandColors.mutedText;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: theme.textTheme.titleSmall),
          Row(
            children: [
              if (danger) ...[
                Icon(LucideIcons.circleAlert, size: 14, color: stateColor),
                const SizedBox(width: AppSpacing.xs),
              ],
              Text(state, style: theme.textTheme.bodySmall?.copyWith(color: stateColor)),
            ],
          ),
          if (detail.isNotEmpty) Text(detail, style: theme.textTheme.bodySmall),
          if (onRetry != null || onDiscard != null)
            Wrap(
              spacing: AppSpacing.sm,
              children: [
                if (onRetry != null)
                  TextButton.icon(
                    onPressed: onRetry,
                    icon: const Icon(LucideIcons.rotateCw, size: 18),
                    label: Text(l10n.retryAction),
                  ),
                if (onDiscard != null)
                  TextButton.icon(
                    onPressed: onDiscard,
                    icon: const Icon(LucideIcons.trash2, size: 18),
                    label: Text(l10n.discardAction),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

/// A copy of the technician's work set aside after a conflict.
class _RecoveredRow extends StatelessWidget {
  const _RecoveredRow({required this.entry, required this.onDelete, super.key});

  final DraftEntry entry;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    Map<String, dynamic>? m;
    try {
      m = asMap(jsonDecode(entry.json));
    } on FormatException {
      m = null;
    }
    final changes = asMapList(m?['changes']);
    final photos = asMapList(m?['photos']);
    final notes = [
      for (final c in changes) ?asString(asMap(asMap(c['payload'])?[Payload.report])?['technician_notes']),
    ].lastOrNull;
    final job = asString(m?['job_number']) ?? '#${entry.jobId}';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.jobRef(job), style: theme.textTheme.titleSmall),
          Text(
            '${formatDateTime(entry.updatedAt)} · ${l10n.recoveredSummary(changes.length, photos.length)}',
            style: theme.textTheme.bodySmall,
          ),
          if (notes != null) SelectableText(l10n.recoveredNotes(notes), style: theme.textTheme.bodyMedium),
          TextButton.icon(
            onPressed: onDelete,
            icon: const Icon(LucideIcons.trash2, size: 18),
            label: Text(l10n.deleteAction),
          ),
        ],
      ),
    );
  }
}
