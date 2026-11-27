import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:uptimex/core/theme/app_tokens.dart';
import 'package:uptimex/core/theme/theme_extensions.dart';
import 'package:uptimex/core/utils/clock.dart';
import 'package:uptimex/domain/job_lifecycle.dart';
import 'package:uptimex/features/technician/jobs/presentation/job_format.dart';
import 'package:uptimex/l10n/app_localizations.dart';

/// "0:07:05", "12:30:00". Hours are not capped at 24.
String formatClock(Duration d) {
  String two(int n) => n.toString().padLeft(2, '0');
  return '${d.inHours}:${two(d.inMinutes % 60)}:${two(d.inSeconds % 60)}';
}

/// The live work timer on job detail. Ticks every second while the job is in
/// progress; shows the stopped total while paused.
class WorkTimer extends ConsumerStatefulWidget {
  const WorkTimer({required this.clock, super.key});

  final WorkClock clock;

  @override
  ConsumerState<WorkTimer> createState() => _WorkTimerState();
}

class _WorkTimerState extends ConsumerState<WorkTimer> {
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(WorkTimer old) {
    super.didUpdateWidget(old);
    _sync();
  }

  void _sync() {
    if (widget.clock.isRunning) {
      _ticker ??= Timer.periodic(
        const Duration(seconds: 1),
        (_) => setState(() {}),
      );
    } else {
      _ticker?.cancel();
      _ticker = null;
    }
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final running = widget.clock.isRunning;
    final worked = widget.clock.workAt(ref.read(clockProvider)());
    final tone = running ? context.statusColors.inProgress : context.statusColors.paused;
    final state = running ? l10n.workTimeRunning : l10n.workTimeStopped;

    return Semantics(
      container: true,
      // Minutes, not seconds, so screen readers aren't flooded.
      label: l10n.workTimeSemantics(
        formatMinutes(l10n, worked.inMinutes),
        state,
      ),
      excludeSemantics: true,
      child: Container(
        key: const Key('detail.workTimer'),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: tone.container,
          borderRadius: BorderRadius.circular(AppRadius.card),
        ),
        child: Row(
          children: [
            Icon(
              running ? LucideIcons.timer : LucideIcons.timerOff,
              color: tone.foreground,
            ),
            const SizedBox(width: AppSpacing.sm),
            // Label above the time, so it fits at any text size.
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${l10n.workTime} · $state',
                    style: theme.textTheme.labelLarge?.copyWith(color: tone.foreground),
                  ),
                  Text(
                    formatClock(worked),
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: tone.foreground,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
