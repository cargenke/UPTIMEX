import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:uptimex/domain/entities/job.dart';
import 'package:uptimex/domain/entities/job_media.dart';
import 'package:uptimex/domain/entities/report.dart';

part 'job_detail.freezed.dart';

/// Everything shown on the job detail screen (GET /jobs/{id}).
@freezed
abstract class JobDetail with _$JobDetail {
  const factory JobDetail({
    required Job job,
    String? problemDescription,
    DateTime? requestedDate,
    int? expectedDurationMinutes,
    DateTime? dispatchedAt,
    DateTime? arrivedAt,
    DateTime? startedAt,
    DateTime? pausedAt,
    String? pauseReason,
    DateTime? completedAt,
    String? jobTypeName,
    @Default(false) bool requiresSignature,
    @Default(CustomerInfo()) CustomerInfo customer,
    @Default(SiteInfo()) SiteInfo site,
    EquipmentInfo? equipment,
    @Default(JobReport()) JobReport report,

    /// The job's custom form (`report.fields`); empty for most job types.
    @Default([]) List<ReportField> reportFields,
    @Default([]) List<JobPart> parts,
    double? partsTotal,
    String? partsProductLine,
    @Default([]) List<JobPhoto> photos,

    /// Customer signature.
    SignatureInfo? signature,

    /// Technician signature (`technician_signature`, Nov 2026).
    SignatureInfo? technicianSignature,

    /// Sub jobs mapped to the job type (`report.sub_job_options`).
    @Default([]) List<SubJobOption> subJobOptions,

    /// A sub job must be chosen before completing (`report.sub_job_required`).
    @Default(false) bool subJobRequired,

    /// The site's name and address, to prefill the work location.
    String? workLocationSuggestion,

    /// AMC-covered or paid job (`billing`). Null when the server sends none.
    BillingInfo? billing,
    @Default(0) int messagesCount,
    @Default([]) List<TimelineEvent> timeline,
    @Default(JobActions()) JobActions actions,
  }) = _JobDetail;

  const JobDetail._();

  /// The fullest problem text available.
  String? get problemText => problemDescription ?? job.problem;

  int get partsCount => parts.length;
  int get photosCount => photos.length;
  bool get hasSignature => signature != null;

  /// The server's `parts_total`, else the sum of the line totals.
  double? get partsTotalOrSum {
    if (partsTotal case final t? when t > 0) return t;
    final totals = parts.map((p) => p.total).whereType<double>();
    return totals.isEmpty ? partsTotal : totals.fold<double>(0, (a, b) => a + b);
  }
}

@freezed
abstract class CustomerInfo with _$CustomerInfo {
  const factory CustomerInfo({
    String? company,
    String? name,
    String? phone,
    String? contact,
  }) = _CustomerInfo;

  const CustomerInfo._();

  bool get isEmpty => company == null && name == null && phone == null && contact == null;
}

@freezed
abstract class SiteInfo with _$SiteInfo {
  const factory SiteInfo({
    String? name,
    String? address,
    String? town,
    double? latitude,
    double? longitude,
    String? notes,
    String? mapsUrl,
  }) = _SiteInfo;

  const SiteInfo._();

  bool get hasCoordinates => latitude != null && longitude != null;

  /// One line for a maps search: address, then name, then town.
  String? get searchQuery {
    final parts = [address, name, town].whereType<String>().toSet().toList();
    return parts.isEmpty ? null : parts.join(', ');
  }
}

@freezed
abstract class EquipmentInfo with _$EquipmentInfo {
  const factory EquipmentInfo({
    String? name,
    String? serialNumber,
    String? model,
    String? manufacturer,
    String? productLine,
  }) = _EquipmentInfo;
}

@freezed
abstract class JobReport with _$JobReport {
  const factory JobReport({
    String? technicianNotes,
    String? technicianRecommendation,
    String? customerComments,
    int? travelMinutes,
    int? workMinutes,
    int? breakMinutes,

    /// Saved sub job (`report.sub_job_id`).
    String? subJobId,

    /// Saved work location (`report.work_location`).
    String? workLocation,
    double? workLatitude,
    double? workLongitude,
  }) = _JobReport;

  const JobReport._();

  bool get hasNotes => technicianNotes != null || technicianRecommendation != null || customerComments != null;
  bool get hasTime => travelMinutes != null || workMinutes != null || breakMinutes != null;
}

@freezed
abstract class TimelineEvent with _$TimelineEvent {
  const factory TimelineEvent({
    String? status,
    String? label,
    DateTime? at,
    String? by,
    String? note,
  }) = _TimelineEvent;
}

/// What the server allows right now. The UI shows only these actions.
@freezed
abstract class JobActions with _$JobActions {
  const factory JobActions({
    @Default(false) bool canStart,
    @Default(false) bool canPause,
    @Default(false) bool canResume,
    @Default(false) bool canSaveReport,
    @Default(false) bool canAddParts,
    @Default(false) bool canAddPhotos,
    @Default(false) bool canComplete,
    @Default(false) bool signatureRequired,

    /// What the server still needs before Complete, `{field: message}`
    /// (e.g. `sub_job_id: "Choose the sub job."`). Empty when ready.
    @Default(<String, String>{}) Map<String, String> missingToComplete,
  }) = _JobActions;
}

/// One choice for the sub job (`report.sub_job_options[]`).
@freezed
abstract class SubJobOption with _$SubJobOption {
  const factory SubJobOption({required String id, required String name}) = _SubJobOption;
}

enum BillingBasis { amc, paid, unknown }

/// `billing` on the job detail: covered by the customer's AMC or a paid job.
@freezed
abstract class BillingInfo with _$BillingInfo {
  const factory BillingInfo({
    @Default(BillingBasis.unknown) BillingBasis basis,

    /// Ready to show, e.g. "Covered by AMC (AMC-2026-014, until 11 Nov 2027)".
    String? label,
    @Default(false) bool unitOnAmc,
    AmcContract? contract,
  }) = _BillingInfo;
}

/// The AMC contract behind a covered job.
@freezed
abstract class AmcContract with _$AmcContract {
  const factory AmcContract({
    String? number,
    String? name,
    DateTime? startDate,
    DateTime? endDate,
    @Default(false) bool current,

    /// What the contract covers. TODO(verify): item shape; parsed as text lines.
    @Default([]) List<String> coverage,
  }) = _AmcContract;
}
