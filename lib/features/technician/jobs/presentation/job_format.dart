import 'package:intl/intl.dart';
import 'package:uptimex/core/utils/formatters.dart';
import 'package:uptimex/domain/entities/job.dart';
import 'package:uptimex/domain/entities/job_priority.dart';
import 'package:uptimex/domain/entities/job_status.dart';
import 'package:uptimex/domain/today_plan.dart';
import 'package:uptimex/l10n/app_localizations.dart';

extension JobStatusL10n on JobStatus {
  String label(AppLocalizations l10n) => switch (this) {
    JobStatus.dispatched => l10n.statusDispatched,
    JobStatus.inProgress => l10n.statusInProgress,
    JobStatus.paused => l10n.statusPaused,
    JobStatus.completed => l10n.statusCompleted,
    JobStatus.invoiced => l10n.statusInvoiced,
    JobStatus.paid => l10n.statusPaid,
    JobStatus.cancelled => l10n.statusCancelled,
    JobStatus.unknown => l10n.statusUnknown,
  };
}

extension JobPriorityL10n on JobPriority {
  String label(AppLocalizations l10n) => switch (this) {
    JobPriority.low => l10n.priorityLow,
    JobPriority.normal => l10n.priorityNormal,
    JobPriority.high => l10n.priorityHigh,
    JobPriority.urgent => l10n.priorityUrgent,
  };
}

/// e.g. "Today · 18:20", "Tomorrow", "Mon 9 Nov · 08:00", "Overdue · Tue 3 Nov".
String scheduleLabel(AppLocalizations l10n, Job job, DateTime now) {
  final date = job.scheduledDate;
  if (date == null) return l10n.scheduleUnscheduled;
  final shortDate = DateFormat('EEE d MMM').format(date);
  final day = switch (scheduleDay(job, now)) {
    ScheduleDay.today => l10n.scheduleToday,
    ScheduleDay.tomorrow => l10n.scheduleTomorrow,
    ScheduleDay.overdue => l10n.scheduleOverdue(shortDate),
    _ => shortDate,
  };
  final time = job.scheduledTime;
  return time == null ? day : l10n.scheduleWithTime(day, time);
}

/// "45 min" / "1 h 20 min".
String formatMinutes(AppLocalizations l10n, int minutes) {
  if (minutes < 60) return l10n.minutesShort(minutes);
  return l10n.hoursMinutesShort(minutes ~/ 60, minutes % 60);
}

/// "Tue 3 Nov, 16:18".
String formatDateTime(DateTime d) => '${DateFormat('EEE d MMM').format(d)}, ${AppFormat.time(d)}';

/// Kenyan shillings, e.g. "KES 16,531".
String formatKes(num amount) => NumberFormat.currency(symbol: 'KES ', decimalDigits: 0).format(amount);
