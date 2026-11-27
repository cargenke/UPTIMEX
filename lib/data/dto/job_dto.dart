import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:uptimex/core/utils/json_read.dart';
import 'package:uptimex/domain/entities/job.dart';
import 'package:uptimex/domain/entities/job_priority.dart';
import 'package:uptimex/domain/entities/job_status.dart';

part 'job_dto.freezed.dart';
part 'job_dto.g.dart';

// Confirmed against hive-test (2026-11-12). Fixtures in test/fixtures/real/:
// jobs_active.json, jobs_history.json, jobs_history_page2.json, summary.json.
//
// GET /jobs?filter=active|history ->
//   { data: [ { id, job_number, status, status_label, priority, type, customer, site,
//               equipment, serial_number, scheduled_date, scheduled_time, problem,
//               updated_at } ],
//     meta: { current_page, last_page, per_page: 20, total } }

@freezed
abstract class JobDto with _$JobDto {
  const factory JobDto({
    @JsonKey(fromJson: asId) @Default('') String id,
    @JsonKey(fromJson: asString) String? jobNumber,
    @JsonKey(fromJson: JobStatus.fromApi) @Default(JobStatus.unknown) JobStatus status,
    @JsonKey(fromJson: asString) String? statusLabel,
    @JsonKey(fromJson: JobPriority.fromApi) @Default(JobPriority.normal) JobPriority priority,
    @JsonKey(fromJson: asString) String? type,
    @JsonKey(fromJson: asString) String? customer,
    @JsonKey(fromJson: asString) String? site,
    @JsonKey(fromJson: asString) String? equipment,
    @JsonKey(fromJson: asString) String? serialNumber,
    @JsonKey(fromJson: asDateTime) DateTime? scheduledDate,
    @JsonKey(fromJson: asString) String? scheduledTime,
    @JsonKey(fromJson: asString) String? problem,
    @JsonKey(fromJson: asDateTime) DateTime? updatedAt,
  }) = _JobDto;

  const JobDto._();

  factory JobDto.fromJson(Map<String, dynamic> json) => _$JobDtoFromJson(json);

  Job toEntity() => Job(
    id: id,
    status: status,
    priority: priority,
    number: jobNumber,
    statusLabel: statusLabel,
    type: type,
    customerName: customer,
    siteName: site,
    equipment: equipment,
    serialNumber: serialNumber,
    scheduledDate: scheduledDate,
    scheduledTime: scheduledTime,
    problem: problem,
    updatedAt: updatedAt,
  );

  /// Parses list items. Entries without an id are skipped, and a bad entry never
  /// fails the whole list.
  static List<JobDto> listFrom(Object? raw) {
    final result = <JobDto>[];
    for (final m in asMapList(raw)) {
      try {
        final dto = JobDto.fromJson(m);
        if (dto.id.isNotEmpty) result.add(dto);
      } on Object {
        // Skip malformed entries.
      }
    }
    return result;
  }

  /// Parses a /jobs body: `{ data: [...], meta: {...} }`. A bare list is accepted too.
  static Paged<Job> pageFromBody(Object? body) {
    final map = asMap(body);
    final items = listFrom(
      map == null ? body : map['data'],
    ).map((d) => d.toEntity()).toList();
    final meta = asMap(map?['meta']);
    return Paged(
      items: items,
      currentPage: asInt(meta?['current_page']) ?? 1,
      lastPage: asInt(meta?['last_page']) ?? 1,
      total: asInt(meta?['total']) ?? items.length,
    );
  }
}

@freezed
abstract class SummaryDto with _$SummaryDto {
  const factory SummaryDto({
    @JsonKey(fromJson: asInt) int? toDo,
    @JsonKey(fromJson: asInt) int? inProgress,
    @JsonKey(fromJson: asInt) int? paused,
    @JsonKey(fromJson: asInt) int? today,
    @JsonKey(fromJson: asInt) int? completedThisMonth,
  }) = _SummaryDto;

  const SummaryDto._();

  factory SummaryDto.fromJson(Map<String, dynamic> json) => _$SummaryDtoFromJson(json);

  static SummaryDto fromBody(Object? body) => SummaryDto.fromJson(asMap(unwrapData(body)) ?? const <String, dynamic>{});

  DaySummary toEntity() {
    int c(int? v) => (v ?? 0).clamp(0, 9999);
    return DaySummary(
      toDo: c(toDo),
      inProgress: c(inProgress),
      paused: c(paused),
      today: c(today),
      completedThisMonth: c(completedThisMonth),
    );
  }
}
