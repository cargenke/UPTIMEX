import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:uptimex/core/theme/app_tokens.dart';
import 'package:uptimex/core/theme/theme_extensions.dart';
import 'package:uptimex/domain/entities/job_status.dart';
import 'package:uptimex/l10n/app_localizations.dart';

/// Assigned → Working → Done. A paused job shows the middle step as "Paused" in
/// amber. Cancelled and unknown jobs show no stepper (a banner explains them).
class StatusStepper extends StatelessWidget {
  const StatusStepper({required this.status, super.key});

  final JobStatus status;

  @override
  Widget build(BuildContext context) {
    if (status == JobStatus.cancelled || status == JobStatus.unknown) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final colors = context.statusColors;
    final current = switch (status) {
      JobStatus.dispatched => 0,
      JobStatus.inProgress || JobStatus.paused => 1,
      _ => 2,
    };
    final paused = status == JobStatus.paused;
    final steps = [
      (l10n.stepAssigned, LucideIcons.calendarClock, colors.dispatched),
      (
        paused ? l10n.statusPaused : l10n.stepWorking,
        paused ? LucideIcons.pause : LucideIcons.wrench,
        paused ? colors.paused : colors.inProgress,
      ),
      (l10n.stepDone, LucideIcons.circleCheck, colors.completed),
    ];
    final muted = context.brandColors.mutedText;
    final border = context.brandColors.border;

    return Semantics(
      label: '${steps[current].$1}, step ${current + 1} of ${steps.length}',
      excludeSemantics: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < steps.length; i++) ...[
            Expanded(
              child: Column(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: i <= current ? steps[i].$3.container : Colors.transparent,
                      border: Border.all(
                        color: i <= current ? steps[i].$3.foreground : border,
                        width: 2,
                      ),
                    ),
                    child: Icon(
                      i < current ? LucideIcons.check : steps[i].$2,
                      size: 18,
                      color: i <= current ? steps[i].$3.foreground : muted,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    steps[i].$1,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: i == current ? steps[i].$3.foreground : muted,
                      fontWeight: i == current ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            if (i < steps.length - 1)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 17),
                  child: Container(
                    height: 2,
                    color: i < current ? steps[i].$3.foreground : border,
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}
