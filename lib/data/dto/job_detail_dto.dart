import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:uptimex/core/utils/json_read.dart';
import 'package:uptimex/data/dto/job_dto.dart';
import 'package:uptimex/data/dto/job_media_parsers.dart';
import 'package:uptimex/data/dto/report_parsers.dart';
import 'package:uptimex/data/dto/work_parsers.dart';
import 'package:uptimex/domain/entities/job_detail.dart';
import 'package:uptimex/domain/entities/job_media.dart';
import 'package:uptimex/domain/entities/report.dart';

part 'job_detail_dto.freezed.dart';
part 'job_detail_dto.g.dart';

// GET /jobs/{id} -> { data: { <all list fields>, ...detail fields } }
// Confirmed on hive-test (2026-11-12), test/fixtures/real/job_detail.json.
// November 2026 additions (TECHNICIAN_API.md, not yet captured): billing,
// technician_signature, report.{technician_recommendation, sub_job_id, sub_job_options,
// sub_job_required, work_location, work_location_suggestion, work_latitude,
// work_longitude} and actions.missing_to_complete. See work_parsers.dart.
// The captured job had NO parts, photos, signature, conversation or report fields.
// Parts, photos and signature go through the guessing parsers in job_media_parsers.dart;
// conversation and report fields stay raw maps. TODO(verify).

Object? _self(Map<dynamic, dynamic> json, String _) => json;

JobDto _jobFromJson(Object? v) => JobDto.fromJson(asMap(v) ?? const <String, dynamic>{});

T? _obj<T>(Object? v, T Function(Map<String, dynamic>) f) {
  final m = asMap(v);
  if (m == null) return null;
  try {
    return f(m);
  } on Object {
    return null;
  }
}

JobTypeDto? _jobTypeFromJson(Object? v) => _obj(v, JobTypeDto.fromJson);
CustomerDetailsDto? _customerFromJson(Object? v) => _obj(v, CustomerDetailsDto.fromJson);
SiteDetailsDto? _siteFromJson(Object? v) => _obj(v, SiteDetailsDto.fromJson);
EquipmentDetailsDto? _equipmentFromJson(Object? v) => _obj(v, EquipmentDetailsDto.fromJson);
ReportDto? _reportFromJson(Object? v) => _obj(v, ReportDto.fromJson);
JobActionsDto _actionsFromJson(Object? v) => _obj(v, JobActionsDto.fromJson) ?? const JobActionsDto();
List<TimelineEntryDto> _timelineFromJson(Object? v) =>
    asMapList(v).map((m) => _obj(m, TimelineEntryDto.fromJson)).whereType<TimelineEntryDto>().toList();
List<Map<String, dynamic>> _rawList(Object? v) => asMapList(v);
bool _boolFalse(Object? v) => asBool(v) ?? false;

/// An id that may be absent: null, '' and 0 mean "none".
String? _optionalId(Object? v) {
  final s = asString(v);
  return s == null || s.isEmpty || s == '0' ? null : s;
}

@freezed
abstract class JobDetailDto with _$JobDetailDto {
  const factory JobDetailDto({
    /// The list-item fields (id, job_number, status, customer, site, ...).
    @JsonKey(readValue: _self, fromJson: _jobFromJson, includeToJson: false) required JobDto job,
    @JsonKey(fromJson: asString) String? problemDescription,
    @JsonKey(fromJson: asDateTime) DateTime? requestedDate,
    @JsonKey(fromJson: asInt) int? expectedDurationMinutes,
    @JsonKey(fromJson: asDateTime) DateTime? dispatchedAt,
    @JsonKey(fromJson: asDateTime) DateTime? arrivedAt,
    @JsonKey(fromJson: asDateTime) DateTime? startedAt,
    @JsonKey(fromJson: asDateTime) DateTime? pausedAt,
    @JsonKey(fromJson: asString) String? pauseReason,
    @JsonKey(fromJson: asDateTime) DateTime? completedAt,
    @JsonKey(fromJson: _jobTypeFromJson, includeToJson: false) JobTypeDto? jobType,
    @JsonKey(fromJson: _customerFromJson, includeToJson: false) CustomerDetailsDto? customerDetails,
    @JsonKey(fromJson: _siteFromJson, includeToJson: false) SiteDetailsDto? siteDetails,
    @JsonKey(fromJson: _equipmentFromJson, includeToJson: false) EquipmentDetailsDto? equipmentDetails,
    @JsonKey(fromJson: _reportFromJson, includeToJson: false) ReportDto? report,
    // TODO(verify): item shape (was empty in the sample).
    @JsonKey(fromJson: _rawList) @Default([]) List<Map<String, dynamic>> parts,
    @JsonKey(fromJson: asDouble) double? partsTotal,
    @JsonKey(fromJson: asString) String? partsProductLine,
    // TODO(verify): item shape (was empty in the sample).
    @JsonKey(fromJson: _rawList) @Default([]) List<Map<String, dynamic>> photos,

    /// Customer signature: null or `{signed_at, url}`.
    @JsonKey(includeToJson: false) Object? signature,

    /// Technician signature: null or `{signed_at, url}`.
    @JsonKey(includeToJson: false) Object? technicianSignature,

    /// `{basis, label, unit_on_amc, contract}`; parsed by [parseBilling].
    @JsonKey(includeToJson: false) Object? billing,
    // TODO(verify): job conversation exists; message shape unknown (was empty).
    @JsonKey(fromJson: _rawList) @Default([]) List<Map<String, dynamic>> conversation,
    @JsonKey(fromJson: _timelineFromJson, includeToJson: false) @Default([]) List<TimelineEntryDto> timeline,
    @JsonKey(fromJson: _actionsFromJson, includeToJson: false) @Default(JobActionsDto()) JobActionsDto actions,
  }) = _JobDetailDto;

  const JobDetailDto._();

  factory JobDetailDto.fromJson(Map<String, dynamic> json) => _$JobDetailDtoFromJson(json);

  JobDetail toEntity() {
    final c = customerDetails;
    final st = siteDetails;
    final e = equipmentDetails;
    final r = report;
    final a = actions;
    return JobDetail(
      job: job.toEntity(),
      problemDescription: problemDescription,
      requestedDate: requestedDate,
      expectedDurationMinutes: expectedDurationMinutes,
      dispatchedAt: dispatchedAt,
      arrivedAt: arrivedAt,
      startedAt: startedAt,
      pausedAt: pausedAt,
      pauseReason: pauseReason,
      completedAt: completedAt,
      jobTypeName: jobType?.name ?? job.type,
      requiresSignature: (jobType?.requiresSignature ?? false) || a.signatureRequired,
      customer: CustomerInfo(
        company: c?.company,
        name: c?.name ?? job.customer,
        phone: c?.phone,
        contact: c?.contact,
      ),
      site: SiteInfo(
        name: st?.name ?? job.site,
        address: st?.address,
        town: st?.town,
        latitude: st?.latitude,
        longitude: st?.longitude,
        notes: st?.notes,
        mapsUrl: st?.mapsUrl,
      ),
      equipment: e == null && job.equipment == null
          ? null
          : EquipmentInfo(
              name: e?.name ?? job.equipment,
              serialNumber: e?.serialNumber ?? job.serialNumber,
              model: e?.model,
              manufacturer: e?.manufacturer,
              productLine: e?.productLine,
            ),
      report: JobReport(
        technicianNotes: r?.technicianNotes,
        technicianRecommendation: r?.technicianRecommendation,
        customerComments: r?.customerComments,
        travelMinutes: r?.travelMinutes,
        workMinutes: r?.workMinutes,
        breakMinutes: r?.breakMinutes,
        subJobId: r?.subJobId,
        workLocation: r?.workLocation,
        workLatitude: r?.workLatitude,
        workLongitude: r?.workLongitude,
      ),
      subJobOptions: parseSubJobOptions(r?.subJobOptions),
      subJobRequired: r?.subJobRequired ?? false,
      workLocationSuggestion: r?.workLocationSuggestion,
      billing: parseBilling(billing),
      technicianSignature: parseSignature(technicianSignature),
      reportFields: (r?.fields ?? const []).map(parseReportField).whereType<ReportField>().toList(),
      parts: parts.map(parseJobPart).whereType<JobPart>().toList(),
      partsTotal: partsTotal,
      partsProductLine: partsProductLine,
      photos: photos.map(parseJobPhoto).whereType<JobPhoto>().toList(),
      signature: parseSignature(signature),
      messagesCount: conversation.length,
      timeline: [
        for (final t in timeline)
          TimelineEvent(
            status: t.status,
            label: t.label,
            at: t.at,
            by: t.by,
            note: t.note,
          ),
      ],
      actions: JobActions(
        canStart: a.canStart,
        canPause: a.canPause,
        canResume: a.canResume,
        canSaveReport: a.canSaveReport,
        canAddParts: a.canAddParts,
        canAddPhotos: a.canAddPhotos,
        canComplete: a.canComplete,
        signatureRequired: a.signatureRequired,
        missingToComplete: parseMissingToComplete(a.missingToComplete),
      ),
    );
  }

  static JobDetailDto? fromBody(Object? body) {
    final m = asMap(unwrapData(body));
    return m == null ? null : JobDetailDto.fromJson(m);
  }
}

@freezed
abstract class JobTypeDto with _$JobTypeDto {
  const factory JobTypeDto({
    @JsonKey(fromJson: asId) @Default('') String id,
    @JsonKey(fromJson: asString) String? name,
    @JsonKey(fromJson: _boolFalse) @Default(false) bool requiresSignature,
  }) = _JobTypeDto;

  factory JobTypeDto.fromJson(Map<String, dynamic> json) => _$JobTypeDtoFromJson(json);
}

@freezed
abstract class CustomerDetailsDto with _$CustomerDetailsDto {
  const factory CustomerDetailsDto({
    @JsonKey(fromJson: asString) String? company,
    @JsonKey(fromJson: asString) String? name,
    @JsonKey(fromJson: asString) String? phone,
    @JsonKey(fromJson: asString) String? contact,
  }) = _CustomerDetailsDto;

  factory CustomerDetailsDto.fromJson(Map<String, dynamic> json) => _$CustomerDetailsDtoFromJson(json);
}

@freezed
abstract class SiteDetailsDto with _$SiteDetailsDto {
  const factory SiteDetailsDto({
    @JsonKey(fromJson: asString) String? name,
    @JsonKey(fromJson: asString) String? address,
    @JsonKey(fromJson: asString) String? town,
    @JsonKey(fromJson: asDouble) double? latitude,
    @JsonKey(fromJson: asDouble) double? longitude,
    @JsonKey(fromJson: asString) String? notes,
    @JsonKey(fromJson: asString) String? mapsUrl,
  }) = _SiteDetailsDto;

  factory SiteDetailsDto.fromJson(Map<String, dynamic> json) => _$SiteDetailsDtoFromJson(json);
}

@freezed
abstract class EquipmentDetailsDto with _$EquipmentDetailsDto {
  const factory EquipmentDetailsDto({
    @JsonKey(fromJson: asId) @Default('') String id,
    @JsonKey(fromJson: asString) String? name,
    @JsonKey(fromJson: asString) String? serialNumber,
    @JsonKey(fromJson: asString) String? model,
    @JsonKey(fromJson: asString) String? manufacturer,
    @JsonKey(fromJson: asString) String? productLine,
  }) = _EquipmentDetailsDto;

  factory EquipmentDetailsDto.fromJson(Map<String, dynamic> json) => _$EquipmentDetailsDtoFromJson(json);
}

@freezed
abstract class ReportDto with _$ReportDto {
  const factory ReportDto({
    @JsonKey(fromJson: asString) String? technicianNotes,
    @JsonKey(fromJson: asString) String? technicianRecommendation,
    @JsonKey(fromJson: asString) String? customerComments,
    @JsonKey(fromJson: asInt) int? travelMinutes,
    @JsonKey(fromJson: asInt) int? workMinutes,
    @JsonKey(fromJson: asInt) int? breakMinutes,
    @JsonKey(fromJson: _optionalId) String? subJobId,
    @JsonKey(includeToJson: false) Object? subJobOptions,
    @JsonKey(fromJson: _boolFalse) @Default(false) bool subJobRequired,
    @JsonKey(fromJson: asString) String? workLocation,
    @JsonKey(fromJson: asString) String? workLocationSuggestion,
    @JsonKey(fromJson: asDouble) double? workLatitude,
    @JsonKey(fromJson: asDouble) double? workLongitude,

    /// The job type's report template: `[{id, label, key, type, options, required, answer}]`.
    @JsonKey(fromJson: _rawList) @Default([]) List<Map<String, dynamic>> fields,
  }) = _ReportDto;

  factory ReportDto.fromJson(Map<String, dynamic> json) => _$ReportDtoFromJson(json);
}

@freezed
abstract class TimelineEntryDto with _$TimelineEntryDto {
  const factory TimelineEntryDto({
    /// Raw server status (new, scheduled, dispatched, in_progress, ...).
    @JsonKey(fromJson: asString) String? status,
    @JsonKey(fromJson: asString) String? label,
    @JsonKey(fromJson: asDateTime) DateTime? at,
    @JsonKey(fromJson: asString) String? by,
    @JsonKey(fromJson: asString) String? note,
  }) = _TimelineEntryDto;

  factory TimelineEntryDto.fromJson(Map<String, dynamic> json) => _$TimelineEntryDtoFromJson(json);
}

/// Server-side permissions for the current state. The UI shows only allowed
/// actions. The local state machine (Phase 3) is the offline fallback.
@freezed
abstract class JobActionsDto with _$JobActionsDto {
  const factory JobActionsDto({
    @JsonKey(fromJson: _boolFalse) @Default(false) bool canStart,
    @JsonKey(fromJson: _boolFalse) @Default(false) bool canPause,
    @JsonKey(fromJson: _boolFalse) @Default(false) bool canResume,
    @JsonKey(fromJson: _boolFalse) @Default(false) bool canSaveReport,
    @JsonKey(fromJson: _boolFalse) @Default(false) bool canAddParts,
    @JsonKey(fromJson: _boolFalse) @Default(false) bool canAddPhotos,
    @JsonKey(fromJson: _boolFalse) @Default(false) bool canComplete,
    @JsonKey(fromJson: _boolFalse) @Default(false) bool signatureRequired,
    @JsonKey(includeToJson: false) Object? missingToComplete,
  }) = _JobActionsDto;

  factory JobActionsDto.fromJson(Map<String, dynamic> json) => _$JobActionsDtoFromJson(json);
}
