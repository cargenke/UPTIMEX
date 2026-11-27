import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:uptimex/core/theme/app_tokens.dart';
import 'package:uptimex/core/theme/theme_extensions.dart';
import 'package:uptimex/domain/entities/job_priority.dart';
import 'package:uptimex/domain/entities/job_status.dart';
import 'package:uptimex/features/technician/jobs/presentation/job_format.dart';
import 'package:uptimex/l10n/app_localizations.dart';

IconData statusIcon(JobStatus s) => switch (s) {
  JobStatus.dispatched => LucideIcons.calendarClock,
  JobStatus.inProgress => LucideIcons.play,
  JobStatus.paused => LucideIcons.pause,
  JobStatus.completed || JobStatus.invoiced || JobStatus.paid => LucideIcons.circleCheck,
  JobStatus.cancelled => LucideIcons.circleX,
  JobStatus.unknown => LucideIcons.circleDot,
};

class _Pill extends StatelessWidget {
  const _Pill({
    required this.icon,
    required this.label,
    required this.tone,
    this.semanticLabel,
  });

  final IconData icon;
  final String label;
  final Tone tone;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticLabel ?? label,
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm + 2,
          vertical: AppSpacing.xs,
        ),
        decoration: BoxDecoration(
          color: tone.container,
          borderRadius: BorderRadius.circular(AppRadius.chip),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: tone.foreground),
            const SizedBox(width: AppSpacing.xs),
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(
                  context,
                ).textTheme.labelMedium?.copyWith(color: tone.foreground),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Status chip: same colours everywhere, always icon + label. Uses the server's
/// label when it has one (e.g. "In Progress").
class StatusChip extends StatelessWidget {
  const StatusChip({required this.status, this.serverLabel, super.key});

  final JobStatus status;
  final String? serverLabel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _Pill(
      icon: statusIcon(status),
      label: serverLabel ?? status.label(l10n),
      tone: context.statusColors.forStatus(status),
    );
  }
}

/// Priority chip. Normal and low are neutral, high is amber, urgent is crimson
/// with its own siren icon.
class PriorityChip extends StatelessWidget {
  const PriorityChip({required this.priority, super.key});

  final JobPriority priority;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.statusColors;
    final (icon, tone) = switch (priority) {
      JobPriority.urgent => (LucideIcons.siren, colors.danger),
      JobPriority.high => (LucideIcons.chevronsUp, colors.warning),
      JobPriority.normal => (LucideIcons.minus, colors.neutral),
      JobPriority.low => (LucideIcons.arrowDown, colors.neutral),
    };
    final label = priority.label(l10n);
    return _Pill(
      icon: icon,
      label: label,
      tone: tone,
      semanticLabel: l10n.priorityLabel(label),
    );
  }
}
