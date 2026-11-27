import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:uptimex/domain/entities/job_priority.dart';
import 'package:uptimex/domain/entities/job_status.dart';

part 'job.freezed.dart';

/// A job as returned by GET /jobs (list item). Confirmed on hive-test.
/// Job detail adds customer, site and equipment details, report, parts,
/// photos, timeline and allowed actions (see `JobDetailDto`).
@freezed
abstract class Job with _$Job {
  const factory Job({
    required String id,
    required JobStatus status,
    @Default(JobPriority.normal) JobPriority priority,

    /// e.g. "FSJ-202611-0002".
    String? number,

    /// Server's display label for the status (e.g. "In Progress").
    String? statusLabel,

    /// Job type name, e.g. Service, Repair, Breakdown.
    String? type,
    String? customerName,

    /// Short site text, e.g. "Nairobi, Nairobi".
    String? siteName,

    /// Equipment brand or name, e.g. "INGERSOLLRAND".
    String? equipment,
    String? serialNumber,

    /// Date only (local midnight).
    DateTime? scheduledDate,

    /// "HH:mm", or null when only a date was set.
    String? scheduledTime,

    /// Customer's problem text (may contain several lines).
    String? problem,
    DateTime? updatedAt,
  }) = _Job;

  const Job._();

  /// Scheduled date and time combined. Null if there is no date; midnight if
  /// there is no time.
  DateTime? get scheduledAt {
    final d = scheduledDate;
    if (d == null) return null;
    final parts = scheduledTime?.split(':');
    final h = parts == null ? null : int.tryParse(parts.first);
    final m = (parts == null || parts.length < 2) ? null : int.tryParse(parts[1]);
    return DateTime(d.year, d.month, d.day, h ?? 0, m ?? 0);
  }
}

/// GET /summary. Confirmed on hive-test:
/// `{ data: { to_do, in_progress, paused, today, completed_this_month } }`.
@freezed
abstract class DaySummary with _$DaySummary {
  const factory DaySummary({
    @Default(0) int toDo,
    @Default(0) int inProgress,
    @Default(0) int paused,
    @Default(0) int today,
    @Default(0) int completedThisMonth,
  }) = _DaySummary;
}

/// One page of a paginated list (`meta` on /jobs).
@freezed
abstract class Paged<T> with _$Paged<T> {
  const factory Paged({
    required List<T> items,
    @Default(1) int currentPage,
    @Default(1) int lastPage,
    @Default(0) int total,
  }) = _Paged<T>;

  const Paged._();

  bool get hasMore => currentPage < lastPage;
}
