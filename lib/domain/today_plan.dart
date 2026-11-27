import 'package:flutter/foundation.dart';
import 'package:uptimex/domain/entities/job.dart';
import 'package:uptimex/domain/entities/job_status.dart';

/// Arranges the technician's active jobs for the Today screen:
/// - [hero]: the job to act on now (in progress, then paused, then the next
///   scheduled job). There is one primary action.
/// - [upcoming]: the rest, as a route timeline in the order the technician
///   should work them.
@immutable
class TodayPlan {
  const TodayPlan({required this.hero, required this.upcoming});

  factory TodayPlan.from(List<Job> active) {
    final sorted = [...active.where((j) => !j.status.isReadOnly)]..sort(compareForRoute);
    if (sorted.isEmpty) return const TodayPlan(hero: null, upcoming: []);
    return TodayPlan(hero: sorted.first, upcoming: sorted.sublist(1));
  }

  final Job? hero;
  final List<Job> upcoming;

  bool get isEmpty => hero == null;
}

/// In progress first, then paused, then assigned by scheduled time (unscheduled
/// last). Ties break on job number so the order is stable.
int compareForRoute(Job a, Job b) {
  int rank(JobStatus s) => switch (s) {
    JobStatus.inProgress => 0,
    JobStatus.paused => 1,
    JobStatus.dispatched => 2,
    _ => 3,
  };
  final byStatus = rank(a.status).compareTo(rank(b.status));
  if (byStatus != 0) return byStatus;
  final at = a.scheduledAt;
  final bt = b.scheduledAt;
  if (at != null && bt != null && at != bt) return at.compareTo(bt);
  if (at == null && bt != null) return 1;
  if (at != null && bt == null) return -1;
  return (a.number ?? a.id).compareTo(b.number ?? b.id);
}

/// When the job is scheduled relative to `now` (local calendar days).
/// `past` is a started job whose date has gone by: it shows its date, not "overdue".
enum ScheduleDay { overdue, past, today, tomorrow, later, unscheduled }

ScheduleDay scheduleDay(Job job, DateTime now) {
  final d = job.scheduledDate;
  if (d == null) return ScheduleDay.unscheduled;
  final today = DateTime(now.year, now.month, now.day);
  final day = DateTime(d.year, d.month, d.day);
  final diff = day.difference(today).inDays;
  if (diff < 0) {
    // Only a job that hasn't started is overdue.
    return job.status == JobStatus.dispatched ? ScheduleDay.overdue : ScheduleDay.past;
  }
  if (diff == 0) return ScheduleDay.today;
  if (diff == 1) return ScheduleDay.tomorrow;
  return ScheduleDay.later;
}
