import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:uptimex/core/theme/app_tokens.dart';
import 'package:uptimex/core/theme/theme_extensions.dart';
import 'package:uptimex/core/utils/launchers.dart';
import 'package:uptimex/core/widgets/primary_button.dart';
import 'package:uptimex/domain/entities/job.dart';
import 'package:uptimex/domain/entities/job_priority.dart';
import 'package:uptimex/domain/today_plan.dart';
import 'package:uptimex/features/technician/jobs/presentation/job_format.dart';
import 'package:uptimex/features/technician/jobs/presentation/widgets/job_chips.dart';
import 'package:uptimex/features/technician/jobs/presentation/widgets/quick_actions.dart';
import 'package:uptimex/l10n/app_localizations.dart';

/// "Service · INGERSOLLRAND".
String? _typeLine(Job job) {
  final parts = [job.type, job.equipment].whereType<String>().toList();
  return parts.isEmpty ? null : parts.join(' · ');
}

class _MetaLine extends StatelessWidget {
  const _MetaLine({required this.icon, required this.text, this.color});

  final IconData icon;
  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final muted = color ?? context.brandColors.mutedText;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Icon(icon, size: 16, color: muted),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              text,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: color),
            ),
          ),
        ],
      ),
    );
  }
}

/// The primary button on the hero card.
typedef HeroAction = ({
  String label,
  String? busyLabel,
  IconData icon,
  VoidCallback onPressed,
  bool busy,
});

/// The Today screen hero: the job to act on now, with ONE large primary button
/// that changes with state (Start / Resume / Complete). Tapping the card opens the job.
class HeroJobCard extends StatelessWidget {
  const HeroJobCard({
    required this.job,
    required this.now,
    required this.onOpen,
    required this.action,
    super.key,
  });

  final Job job;
  final DateTime now;
  final VoidCallback onOpen;
  final HeroAction action;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final overdue = scheduleDay(job, now) == ScheduleDay.overdue;
    final accent = context.statusColors.forStatus(job.status).foreground;

    return Card(
      key: const Key('today.hero'),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpen,
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border(left: BorderSide(color: accent, width: 4)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  job.status.isActive ? l10n.currentJob : l10n.nextJob,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: context.brandColors.mutedText,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    StatusChip(
                      status: job.status,
                      serverLabel: job.statusLabel,
                    ),
                    if (job.priority != JobPriority.normal) PriorityChip(priority: job.priority),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  job.customerName ?? job.number ?? '',
                  style: theme.textTheme.titleLarge,
                ),
                if (job.number != null && job.customerName != null) Text(job.number!, style: theme.textTheme.bodySmall),
                const SizedBox(height: AppSpacing.xs),
                if (_typeLine(job) case final t?) _MetaLine(icon: LucideIcons.wrench, text: t),
                if (job.siteName case final s?) _MetaLine(icon: LucideIcons.mapPin, text: s),
                _MetaLine(
                  icon: overdue ? LucideIcons.triangleAlert : LucideIcons.calendarClock,
                  text: scheduleLabel(l10n, job, now),
                  color: overdue ? context.statusColors.danger.foreground : null,
                ),
                if (job.problem case final p?) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    p,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium,
                  ),
                ],
                const SizedBox(height: AppSpacing.lg),
                PrimaryButton(
                  key: const Key('today.hero.primary'),
                  label: action.label,
                  busyLabel: action.busyLabel,
                  icon: action.icon,
                  busy: action.busy,
                  onPressed: action.onPressed,
                ),
                const SizedBox(height: AppSpacing.sm),
                NavigateButton(
                  uri: buildMapsUri(query: job.siteName),
                  expanded: true,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// One stop on the Today route timeline.
class TimelineJobTile extends StatelessWidget {
  const TimelineJobTile({
    required this.job,
    required this.now,
    required this.onTap,
    this.isLast = false,
    super.key,
  });

  final Job job;
  final DateTime now;
  final VoidCallback onTap;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final tone = context.statusColors.forStatus(job.status);
    final border = context.brandColors.border;
    final overdue = scheduleDay(job, now) == ScheduleDay.overdue;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.card),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: 28,
              child: Column(
                children: [
                  const SizedBox(height: AppSpacing.lg + 2),
                  Container(
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: tone.container,
                      border: Border.all(color: tone.foreground, width: 2),
                    ),
                  ),
                  if (!isLast) Expanded(child: Container(width: 2, color: border)),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      scheduleLabel(l10n, job, now),
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: overdue ? context.statusColors.danger.foreground : context.brandColors.mutedText,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      job.customerName ?? job.number ?? '',
                      style: theme.textTheme.titleMedium,
                    ),
                    Text(
                      [
                        job.number,
                        job.siteName,
                      ].whereType<String>().join(' · '),
                      style: theme.textTheme.bodySmall,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.xs,
                      children: [
                        StatusChip(
                          status: job.status,
                          serverLabel: job.statusLabel,
                        ),
                        if (job.priority != JobPriority.normal) PriorityChip(priority: job.priority),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            Icon(
              LucideIcons.chevronRight,
              size: 20,
              color: context.brandColors.mutedText,
            ),
          ],
        ),
      ),
    );
  }
}

/// A job row in the Jobs list.
class JobListCard extends StatelessWidget {
  const JobListCard({
    required this.job,
    required this.now,
    required this.onTap,
    super.key,
  });

  final Job job;
  final DateTime now;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final overdue = scheduleDay(job, now) == ScheduleDay.overdue;
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.card),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // One wrap, so the job number moves to the next line with large text.
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.xs,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  StatusChip(status: job.status, serverLabel: job.statusLabel),
                  if (job.priority != JobPriority.normal) PriorityChip(priority: job.priority),
                  if (job.number != null) Text(job.number!, style: theme.textTheme.bodySmall),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                job.customerName ?? job.number ?? '',
                style: theme.textTheme.titleMedium,
              ),
              if (_typeLine(job) case final t?) _MetaLine(icon: LucideIcons.wrench, text: t),
              if (job.siteName case final s?) _MetaLine(icon: LucideIcons.mapPin, text: s),
              _MetaLine(
                icon: overdue ? LucideIcons.triangleAlert : LucideIcons.calendarClock,
                text: scheduleLabel(l10n, job, now),
                color: overdue ? context.statusColors.danger.foreground : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
