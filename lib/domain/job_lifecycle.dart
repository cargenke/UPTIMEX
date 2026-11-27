import 'package:flutter/foundation.dart';
import 'package:uptimex/domain/entities/job.dart';
import 'package:uptimex/domain/entities/job_detail.dart';
import 'package:uptimex/domain/entities/job_status.dart';
import 'package:uptimex/domain/today_plan.dart';

/// The technician's lifecycle actions:
/// assigned --start--> in_progress --pause(reason)--> paused --resume--> in_progress,
/// in_progress --complete--> completed.
/// The server is the source of truth: the UI shows only what `JobDetail.actions` allows.
enum JobAction { start, pause, resume, complete }

/// Work and pause time, rebuilt from the job's timeline.
///
/// The API sends `started_at` and `paused_at` but no running total, so the
/// clock adds up the in_progress -> paused/completed intervals in `timeline`.
/// TODO(verify): we assume each pause and resume adds a timeline event with
/// status `paused` / `in_progress` (seen for `in_progress`; not yet seen for a pause).
@immutable
class WorkClock {
  const WorkClock({
    this.workedClosed = Duration.zero,
    this.pausedClosed = Duration.zero,
    this.runningSince,
    this.pausedSince,
  });

  factory WorkClock.from(JobDetail detail) {
    final events = [
      for (final e in detail.timeline)
        if (e.at != null) (status: JobStatus.fromApi(e.status), at: e.at!),
    ]..sort((a, b) => a.at.compareTo(b.at));

    var worked = Duration.zero;
    var paused = Duration.zero;
    DateTime? workStart;
    DateTime? pauseStart;

    void closeWork(DateTime at) {
      if (workStart != null) worked += _nonNegative(at.difference(workStart!));
      workStart = null;
    }

    void closePause(DateTime at) {
      if (pauseStart != null) paused += _nonNegative(at.difference(pauseStart!));
      pauseStart = null;
    }

    for (final e in events) {
      switch (e.status) {
        case JobStatus.inProgress:
          closePause(e.at);
          workStart ??= e.at;
        case JobStatus.paused:
          closeWork(e.at);
          pauseStart ??= e.at;
        case JobStatus.completed || JobStatus.invoiced || JobStatus.paid || JobStatus.cancelled:
          closeWork(e.at);
          closePause(e.at);
        case JobStatus.dispatched || JobStatus.unknown:
          break;
      }
    }

    // Reconcile with the job's current state, in case the timeline is missing events.
    switch (detail.job.status) {
      case JobStatus.inProgress:
        // A pause with no resume event: we don't know when work restarted.
        pauseStart = null;
        workStart ??= worked == Duration.zero ? detail.startedAt : null;
      case JobStatus.paused:
        if (workStart != null) closeWork(detail.pausedAt ?? workStart!);
        pauseStart ??= detail.pausedAt;
      case JobStatus.completed || JobStatus.invoiced || JobStatus.paid || JobStatus.cancelled:
        final end = detail.completedAt;
        if (end != null) {
          closeWork(end);
          closePause(end);
        }
        workStart = null;
        pauseStart = null;
      case JobStatus.dispatched || JobStatus.unknown:
        workStart = null;
        pauseStart = null;
    }

    return WorkClock(
      workedClosed: worked,
      pausedClosed: paused,
      runningSince: workStart,
      pausedSince: pauseStart,
    );
  }

  /// Work time from finished intervals.
  final Duration workedClosed;
  final Duration pausedClosed;

  /// Set while the job is in progress: the start of the current work interval.
  final DateTime? runningSince;

  /// Set while the job is paused.
  final DateTime? pausedSince;

  bool get isRunning => runningSince != null;

  Duration workAt(DateTime now) =>
      workedClosed + (runningSince == null ? Duration.zero : _nonNegative(now.difference(runningSince!)));

  Duration pausedAt(DateTime now) =>
      pausedClosed + (pausedSince == null ? Duration.zero : _nonNegative(now.difference(pausedSince!)));

  bool get hasAny => workedClosed > Duration.zero || pausedClosed > Duration.zero || runningSince != null;

  static Duration _nonNegative(Duration d) => d.isNegative ? Duration.zero : d;
}

/// Client-side checks before starting or resuming a job.
@immutable
class StartCheck {
  const StartCheck({this.otherInProgress, this.otherDay});

  /// Another of the technician's jobs is already in progress. This blocks the
  /// action: one job in progress at a time.
  final Job? otherInProgress;

  /// Set when the job is scheduled for a day other than today. This is a
  /// warning; the technician may confirm and continue.
  final DateTime? otherDay;

  bool get isBlocked => otherInProgress != null;
}

/// [active] is the technician's active job list. Pass [checkDay] false for resume:
/// a job already under way isn't "early" or "late".
StartCheck checkStart(
  Job job,
  Iterable<Job> active,
  DateTime now, {
  bool checkDay = true,
}) {
  Job? other;
  for (final j in active) {
    if (j.id != job.id && j.status == JobStatus.inProgress) {
      other = j;
      break;
    }
  }
  final day = scheduleDay(job, now);
  final otherDay = checkDay && day != ScheduleDay.today && day != ScheduleDay.unscheduled;
  return StartCheck(
    otherInProgress: other,
    otherDay: otherDay ? job.scheduledDate : null,
  );
}
