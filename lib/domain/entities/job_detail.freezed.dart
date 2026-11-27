// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'job_detail.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$JobDetail {

 Job get job; String? get problemDescription; DateTime? get requestedDate; int? get expectedDurationMinutes; DateTime? get dispatchedAt; DateTime? get arrivedAt; DateTime? get startedAt; DateTime? get pausedAt; String? get pauseReason; DateTime? get completedAt; String? get jobTypeName; bool get requiresSignature; CustomerInfo get customer; SiteInfo get site; EquipmentInfo? get equipment; JobReport get report;/// The job's custom form (`report.fields`); empty for most job types.
 List<ReportField> get reportFields; List<JobPart> get parts; double? get partsTotal; String? get partsProductLine; List<JobPhoto> get photos;/// Customer signature.
 SignatureInfo? get signature;/// Technician signature (`technician_signature`, Nov 2026).
 SignatureInfo? get technicianSignature;/// Sub jobs mapped to the job type (`report.sub_job_options`).
 List<SubJobOption> get subJobOptions;/// A sub job must be chosen before completing (`report.sub_job_required`).
 bool get subJobRequired;/// The site's name and address, to prefill the work location.
 String? get workLocationSuggestion;/// AMC-covered or paid job (`billing`). Null when the server sends none.
 BillingInfo? get billing; int get messagesCount; List<TimelineEvent> get timeline; JobActions get actions;
/// Create a copy of JobDetail
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$JobDetailCopyWith<JobDetail> get copyWith => _$JobDetailCopyWithImpl<JobDetail>(this as JobDetail, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is JobDetail&&(identical(other.job, job) || other.job == job)&&(identical(other.problemDescription, problemDescription) || other.problemDescription == problemDescription)&&(identical(other.requestedDate, requestedDate) || other.requestedDate == requestedDate)&&(identical(other.expectedDurationMinutes, expectedDurationMinutes) || other.expectedDurationMinutes == expectedDurationMinutes)&&(identical(other.dispatchedAt, dispatchedAt) || other.dispatchedAt == dispatchedAt)&&(identical(other.arrivedAt, arrivedAt) || other.arrivedAt == arrivedAt)&&(identical(other.startedAt, startedAt) || other.startedAt == startedAt)&&(identical(other.pausedAt, pausedAt) || other.pausedAt == pausedAt)&&(identical(other.pauseReason, pauseReason) || other.pauseReason == pauseReason)&&(identical(other.completedAt, completedAt) || other.completedAt == completedAt)&&(identical(other.jobTypeName, jobTypeName) || other.jobTypeName == jobTypeName)&&(identical(other.requiresSignature, requiresSignature) || other.requiresSignature == requiresSignature)&&(identical(other.customer, customer) || other.customer == customer)&&(identical(other.site, site) || other.site == site)&&(identical(other.equipment, equipment) || other.equipment == equipment)&&(identical(other.report, report) || other.report == report)&&const DeepCollectionEquality().equals(other.reportFields, reportFields)&&const DeepCollectionEquality().equals(other.parts, parts)&&(identical(other.partsTotal, partsTotal) || other.partsTotal == partsTotal)&&(identical(other.partsProductLine, partsProductLine) || other.partsProductLine == partsProductLine)&&const DeepCollectionEquality().equals(other.photos, photos)&&(identical(other.signature, signature) || other.signature == signature)&&(identical(other.technicianSignature, technicianSignature) || other.technicianSignature == technicianSignature)&&const DeepCollectionEquality().equals(other.subJobOptions, subJobOptions)&&(identical(other.subJobRequired, subJobRequired) || other.subJobRequired == subJobRequired)&&(identical(other.workLocationSuggestion, workLocationSuggestion) || other.workLocationSuggestion == workLocationSuggestion)&&(identical(other.billing, billing) || other.billing == billing)&&(identical(other.messagesCount, messagesCount) || other.messagesCount == messagesCount)&&const DeepCollectionEquality().equals(other.timeline, timeline)&&(identical(other.actions, actions) || other.actions == actions));
}


@override
int get hashCode => Object.hashAll([runtimeType,job,problemDescription,requestedDate,expectedDurationMinutes,dispatchedAt,arrivedAt,startedAt,pausedAt,pauseReason,completedAt,jobTypeName,requiresSignature,customer,site,equipment,report,const DeepCollectionEquality().hash(reportFields),const DeepCollectionEquality().hash(parts),partsTotal,partsProductLine,const DeepCollectionEquality().hash(photos),signature,technicianSignature,const DeepCollectionEquality().hash(subJobOptions),subJobRequired,workLocationSuggestion,billing,messagesCount,const DeepCollectionEquality().hash(timeline),actions]);

@override
String toString() {
  return 'JobDetail(job: $job, problemDescription: $problemDescription, requestedDate: $requestedDate, expectedDurationMinutes: $expectedDurationMinutes, dispatchedAt: $dispatchedAt, arrivedAt: $arrivedAt, startedAt: $startedAt, pausedAt: $pausedAt, pauseReason: $pauseReason, completedAt: $completedAt, jobTypeName: $jobTypeName, requiresSignature: $requiresSignature, customer: $customer, site: $site, equipment: $equipment, report: $report, reportFields: $reportFields, parts: $parts, partsTotal: $partsTotal, partsProductLine: $partsProductLine, photos: $photos, signature: $signature, technicianSignature: $technicianSignature, subJobOptions: $subJobOptions, subJobRequired: $subJobRequired, workLocationSuggestion: $workLocationSuggestion, billing: $billing, messagesCount: $messagesCount, timeline: $timeline, actions: $actions)';
}


}

/// @nodoc
abstract mixin class $JobDetailCopyWith<$Res>  {
  factory $JobDetailCopyWith(JobDetail value, $Res Function(JobDetail) _then) = _$JobDetailCopyWithImpl;
@useResult
$Res call({
 Job job, String? problemDescription, DateTime? requestedDate, int? expectedDurationMinutes, DateTime? dispatchedAt, DateTime? arrivedAt, DateTime? startedAt, DateTime? pausedAt, String? pauseReason, DateTime? completedAt, String? jobTypeName, bool requiresSignature, CustomerInfo customer, SiteInfo site, EquipmentInfo? equipment, JobReport report, List<ReportField> reportFields, List<JobPart> parts, double? partsTotal, String? partsProductLine, List<JobPhoto> photos, SignatureInfo? signature, SignatureInfo? technicianSignature, List<SubJobOption> subJobOptions, bool subJobRequired, String? workLocationSuggestion, BillingInfo? billing, int messagesCount, List<TimelineEvent> timeline, JobActions actions
});


$JobCopyWith<$Res> get job;$CustomerInfoCopyWith<$Res> get customer;$SiteInfoCopyWith<$Res> get site;$EquipmentInfoCopyWith<$Res>? get equipment;$JobReportCopyWith<$Res> get report;$BillingInfoCopyWith<$Res>? get billing;$JobActionsCopyWith<$Res> get actions;

}
/// @nodoc
class _$JobDetailCopyWithImpl<$Res>
    implements $JobDetailCopyWith<$Res> {
  _$JobDetailCopyWithImpl(this._self, this._then);

  final JobDetail _self;
  final $Res Function(JobDetail) _then;

/// Create a copy of JobDetail
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? job = null,Object? problemDescription = freezed,Object? requestedDate = freezed,Object? expectedDurationMinutes = freezed,Object? dispatchedAt = freezed,Object? arrivedAt = freezed,Object? startedAt = freezed,Object? pausedAt = freezed,Object? pauseReason = freezed,Object? completedAt = freezed,Object? jobTypeName = freezed,Object? requiresSignature = null,Object? customer = null,Object? site = null,Object? equipment = freezed,Object? report = null,Object? reportFields = null,Object? parts = null,Object? partsTotal = freezed,Object? partsProductLine = freezed,Object? photos = null,Object? signature = freezed,Object? technicianSignature = freezed,Object? subJobOptions = null,Object? subJobRequired = null,Object? workLocationSuggestion = freezed,Object? billing = freezed,Object? messagesCount = null,Object? timeline = null,Object? actions = null,}) {
  return _then(_self.copyWith(
job: null == job ? _self.job : job // ignore: cast_nullable_to_non_nullable
as Job,problemDescription: freezed == problemDescription ? _self.problemDescription : problemDescription // ignore: cast_nullable_to_non_nullable
as String?,requestedDate: freezed == requestedDate ? _self.requestedDate : requestedDate // ignore: cast_nullable_to_non_nullable
as DateTime?,expectedDurationMinutes: freezed == expectedDurationMinutes ? _self.expectedDurationMinutes : expectedDurationMinutes // ignore: cast_nullable_to_non_nullable
as int?,dispatchedAt: freezed == dispatchedAt ? _self.dispatchedAt : dispatchedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,arrivedAt: freezed == arrivedAt ? _self.arrivedAt : arrivedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,startedAt: freezed == startedAt ? _self.startedAt : startedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,pausedAt: freezed == pausedAt ? _self.pausedAt : pausedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,pauseReason: freezed == pauseReason ? _self.pauseReason : pauseReason // ignore: cast_nullable_to_non_nullable
as String?,completedAt: freezed == completedAt ? _self.completedAt : completedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,jobTypeName: freezed == jobTypeName ? _self.jobTypeName : jobTypeName // ignore: cast_nullable_to_non_nullable
as String?,requiresSignature: null == requiresSignature ? _self.requiresSignature : requiresSignature // ignore: cast_nullable_to_non_nullable
as bool,customer: null == customer ? _self.customer : customer // ignore: cast_nullable_to_non_nullable
as CustomerInfo,site: null == site ? _self.site : site // ignore: cast_nullable_to_non_nullable
as SiteInfo,equipment: freezed == equipment ? _self.equipment : equipment // ignore: cast_nullable_to_non_nullable
as EquipmentInfo?,report: null == report ? _self.report : report // ignore: cast_nullable_to_non_nullable
as JobReport,reportFields: null == reportFields ? _self.reportFields : reportFields // ignore: cast_nullable_to_non_nullable
as List<ReportField>,parts: null == parts ? _self.parts : parts // ignore: cast_nullable_to_non_nullable
as List<JobPart>,partsTotal: freezed == partsTotal ? _self.partsTotal : partsTotal // ignore: cast_nullable_to_non_nullable
as double?,partsProductLine: freezed == partsProductLine ? _self.partsProductLine : partsProductLine // ignore: cast_nullable_to_non_nullable
as String?,photos: null == photos ? _self.photos : photos // ignore: cast_nullable_to_non_nullable
as List<JobPhoto>,signature: freezed == signature ? _self.signature : signature // ignore: cast_nullable_to_non_nullable
as SignatureInfo?,technicianSignature: freezed == technicianSignature ? _self.technicianSignature : technicianSignature // ignore: cast_nullable_to_non_nullable
as SignatureInfo?,subJobOptions: null == subJobOptions ? _self.subJobOptions : subJobOptions // ignore: cast_nullable_to_non_nullable
as List<SubJobOption>,subJobRequired: null == subJobRequired ? _self.subJobRequired : subJobRequired // ignore: cast_nullable_to_non_nullable
as bool,workLocationSuggestion: freezed == workLocationSuggestion ? _self.workLocationSuggestion : workLocationSuggestion // ignore: cast_nullable_to_non_nullable
as String?,billing: freezed == billing ? _self.billing : billing // ignore: cast_nullable_to_non_nullable
as BillingInfo?,messagesCount: null == messagesCount ? _self.messagesCount : messagesCount // ignore: cast_nullable_to_non_nullable
as int,timeline: null == timeline ? _self.timeline : timeline // ignore: cast_nullable_to_non_nullable
as List<TimelineEvent>,actions: null == actions ? _self.actions : actions // ignore: cast_nullable_to_non_nullable
as JobActions,
  ));
}
/// Create a copy of JobDetail
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$JobCopyWith<$Res> get job {
  
  return $JobCopyWith<$Res>(_self.job, (value) {
    return _then(_self.copyWith(job: value));
  });
}/// Create a copy of JobDetail
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CustomerInfoCopyWith<$Res> get customer {
  
  return $CustomerInfoCopyWith<$Res>(_self.customer, (value) {
    return _then(_self.copyWith(customer: value));
  });
}/// Create a copy of JobDetail
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SiteInfoCopyWith<$Res> get site {
  
  return $SiteInfoCopyWith<$Res>(_self.site, (value) {
    return _then(_self.copyWith(site: value));
  });
}/// Create a copy of JobDetail
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$EquipmentInfoCopyWith<$Res>? get equipment {
    if (_self.equipment == null) {
    return null;
  }

  return $EquipmentInfoCopyWith<$Res>(_self.equipment!, (value) {
    return _then(_self.copyWith(equipment: value));
  });
}/// Create a copy of JobDetail
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$JobReportCopyWith<$Res> get report {
  
  return $JobReportCopyWith<$Res>(_self.report, (value) {
    return _then(_self.copyWith(report: value));
  });
}/// Create a copy of JobDetail
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BillingInfoCopyWith<$Res>? get billing {
    if (_self.billing == null) {
    return null;
  }

  return $BillingInfoCopyWith<$Res>(_self.billing!, (value) {
    return _then(_self.copyWith(billing: value));
  });
}/// Create a copy of JobDetail
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$JobActionsCopyWith<$Res> get actions {
  
  return $JobActionsCopyWith<$Res>(_self.actions, (value) {
    return _then(_self.copyWith(actions: value));
  });
}
}


/// Adds pattern-matching-related methods to [JobDetail].
extension JobDetailPatterns on JobDetail {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _JobDetail value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _JobDetail() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _JobDetail value)  $default,){
final _that = this;
switch (_that) {
case _JobDetail():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _JobDetail value)?  $default,){
final _that = this;
switch (_that) {
case _JobDetail() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Job job,  String? problemDescription,  DateTime? requestedDate,  int? expectedDurationMinutes,  DateTime? dispatchedAt,  DateTime? arrivedAt,  DateTime? startedAt,  DateTime? pausedAt,  String? pauseReason,  DateTime? completedAt,  String? jobTypeName,  bool requiresSignature,  CustomerInfo customer,  SiteInfo site,  EquipmentInfo? equipment,  JobReport report,  List<ReportField> reportFields,  List<JobPart> parts,  double? partsTotal,  String? partsProductLine,  List<JobPhoto> photos,  SignatureInfo? signature,  SignatureInfo? technicianSignature,  List<SubJobOption> subJobOptions,  bool subJobRequired,  String? workLocationSuggestion,  BillingInfo? billing,  int messagesCount,  List<TimelineEvent> timeline,  JobActions actions)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _JobDetail() when $default != null:
return $default(_that.job,_that.problemDescription,_that.requestedDate,_that.expectedDurationMinutes,_that.dispatchedAt,_that.arrivedAt,_that.startedAt,_that.pausedAt,_that.pauseReason,_that.completedAt,_that.jobTypeName,_that.requiresSignature,_that.customer,_that.site,_that.equipment,_that.report,_that.reportFields,_that.parts,_that.partsTotal,_that.partsProductLine,_that.photos,_that.signature,_that.technicianSignature,_that.subJobOptions,_that.subJobRequired,_that.workLocationSuggestion,_that.billing,_that.messagesCount,_that.timeline,_that.actions);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Job job,  String? problemDescription,  DateTime? requestedDate,  int? expectedDurationMinutes,  DateTime? dispatchedAt,  DateTime? arrivedAt,  DateTime? startedAt,  DateTime? pausedAt,  String? pauseReason,  DateTime? completedAt,  String? jobTypeName,  bool requiresSignature,  CustomerInfo customer,  SiteInfo site,  EquipmentInfo? equipment,  JobReport report,  List<ReportField> reportFields,  List<JobPart> parts,  double? partsTotal,  String? partsProductLine,  List<JobPhoto> photos,  SignatureInfo? signature,  SignatureInfo? technicianSignature,  List<SubJobOption> subJobOptions,  bool subJobRequired,  String? workLocationSuggestion,  BillingInfo? billing,  int messagesCount,  List<TimelineEvent> timeline,  JobActions actions)  $default,) {final _that = this;
switch (_that) {
case _JobDetail():
return $default(_that.job,_that.problemDescription,_that.requestedDate,_that.expectedDurationMinutes,_that.dispatchedAt,_that.arrivedAt,_that.startedAt,_that.pausedAt,_that.pauseReason,_that.completedAt,_that.jobTypeName,_that.requiresSignature,_that.customer,_that.site,_that.equipment,_that.report,_that.reportFields,_that.parts,_that.partsTotal,_that.partsProductLine,_that.photos,_that.signature,_that.technicianSignature,_that.subJobOptions,_that.subJobRequired,_that.workLocationSuggestion,_that.billing,_that.messagesCount,_that.timeline,_that.actions);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Job job,  String? problemDescription,  DateTime? requestedDate,  int? expectedDurationMinutes,  DateTime? dispatchedAt,  DateTime? arrivedAt,  DateTime? startedAt,  DateTime? pausedAt,  String? pauseReason,  DateTime? completedAt,  String? jobTypeName,  bool requiresSignature,  CustomerInfo customer,  SiteInfo site,  EquipmentInfo? equipment,  JobReport report,  List<ReportField> reportFields,  List<JobPart> parts,  double? partsTotal,  String? partsProductLine,  List<JobPhoto> photos,  SignatureInfo? signature,  SignatureInfo? technicianSignature,  List<SubJobOption> subJobOptions,  bool subJobRequired,  String? workLocationSuggestion,  BillingInfo? billing,  int messagesCount,  List<TimelineEvent> timeline,  JobActions actions)?  $default,) {final _that = this;
switch (_that) {
case _JobDetail() when $default != null:
return $default(_that.job,_that.problemDescription,_that.requestedDate,_that.expectedDurationMinutes,_that.dispatchedAt,_that.arrivedAt,_that.startedAt,_that.pausedAt,_that.pauseReason,_that.completedAt,_that.jobTypeName,_that.requiresSignature,_that.customer,_that.site,_that.equipment,_that.report,_that.reportFields,_that.parts,_that.partsTotal,_that.partsProductLine,_that.photos,_that.signature,_that.technicianSignature,_that.subJobOptions,_that.subJobRequired,_that.workLocationSuggestion,_that.billing,_that.messagesCount,_that.timeline,_that.actions);case _:
  return null;

}
}

}

/// @nodoc


class _JobDetail extends JobDetail {
  const _JobDetail({required this.job, this.problemDescription, this.requestedDate, this.expectedDurationMinutes, this.dispatchedAt, this.arrivedAt, this.startedAt, this.pausedAt, this.pauseReason, this.completedAt, this.jobTypeName, this.requiresSignature = false, this.customer = const CustomerInfo(), this.site = const SiteInfo(), this.equipment, this.report = const JobReport(), final  List<ReportField> reportFields = const [], final  List<JobPart> parts = const [], this.partsTotal, this.partsProductLine, final  List<JobPhoto> photos = const [], this.signature, this.technicianSignature, final  List<SubJobOption> subJobOptions = const [], this.subJobRequired = false, this.workLocationSuggestion, this.billing, this.messagesCount = 0, final  List<TimelineEvent> timeline = const [], this.actions = const JobActions()}): _reportFields = reportFields,_parts = parts,_photos = photos,_subJobOptions = subJobOptions,_timeline = timeline,super._();
  

@override final  Job job;
@override final  String? problemDescription;
@override final  DateTime? requestedDate;
@override final  int? expectedDurationMinutes;
@override final  DateTime? dispatchedAt;
@override final  DateTime? arrivedAt;
@override final  DateTime? startedAt;
@override final  DateTime? pausedAt;
@override final  String? pauseReason;
@override final  DateTime? completedAt;
@override final  String? jobTypeName;
@override@JsonKey() final  bool requiresSignature;
@override@JsonKey() final  CustomerInfo customer;
@override@JsonKey() final  SiteInfo site;
@override final  EquipmentInfo? equipment;
@override@JsonKey() final  JobReport report;
/// The job's custom form (`report.fields`); empty for most job types.
 final  List<ReportField> _reportFields;
/// The job's custom form (`report.fields`); empty for most job types.
@override@JsonKey() List<ReportField> get reportFields {
  if (_reportFields is EqualUnmodifiableListView) return _reportFields;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_reportFields);
}

 final  List<JobPart> _parts;
@override@JsonKey() List<JobPart> get parts {
  if (_parts is EqualUnmodifiableListView) return _parts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_parts);
}

@override final  double? partsTotal;
@override final  String? partsProductLine;
 final  List<JobPhoto> _photos;
@override@JsonKey() List<JobPhoto> get photos {
  if (_photos is EqualUnmodifiableListView) return _photos;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_photos);
}

/// Customer signature.
@override final  SignatureInfo? signature;
/// Technician signature (`technician_signature`, Nov 2026).
@override final  SignatureInfo? technicianSignature;
/// Sub jobs mapped to the job type (`report.sub_job_options`).
 final  List<SubJobOption> _subJobOptions;
/// Sub jobs mapped to the job type (`report.sub_job_options`).
@override@JsonKey() List<SubJobOption> get subJobOptions {
  if (_subJobOptions is EqualUnmodifiableListView) return _subJobOptions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_subJobOptions);
}

/// A sub job must be chosen before completing (`report.sub_job_required`).
@override@JsonKey() final  bool subJobRequired;
/// The site's name and address, to prefill the work location.
@override final  String? workLocationSuggestion;
/// AMC-covered or paid job (`billing`). Null when the server sends none.
@override final  BillingInfo? billing;
@override@JsonKey() final  int messagesCount;
 final  List<TimelineEvent> _timeline;
@override@JsonKey() List<TimelineEvent> get timeline {
  if (_timeline is EqualUnmodifiableListView) return _timeline;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_timeline);
}

@override@JsonKey() final  JobActions actions;

/// Create a copy of JobDetail
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$JobDetailCopyWith<_JobDetail> get copyWith => __$JobDetailCopyWithImpl<_JobDetail>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _JobDetail&&(identical(other.job, job) || other.job == job)&&(identical(other.problemDescription, problemDescription) || other.problemDescription == problemDescription)&&(identical(other.requestedDate, requestedDate) || other.requestedDate == requestedDate)&&(identical(other.expectedDurationMinutes, expectedDurationMinutes) || other.expectedDurationMinutes == expectedDurationMinutes)&&(identical(other.dispatchedAt, dispatchedAt) || other.dispatchedAt == dispatchedAt)&&(identical(other.arrivedAt, arrivedAt) || other.arrivedAt == arrivedAt)&&(identical(other.startedAt, startedAt) || other.startedAt == startedAt)&&(identical(other.pausedAt, pausedAt) || other.pausedAt == pausedAt)&&(identical(other.pauseReason, pauseReason) || other.pauseReason == pauseReason)&&(identical(other.completedAt, completedAt) || other.completedAt == completedAt)&&(identical(other.jobTypeName, jobTypeName) || other.jobTypeName == jobTypeName)&&(identical(other.requiresSignature, requiresSignature) || other.requiresSignature == requiresSignature)&&(identical(other.customer, customer) || other.customer == customer)&&(identical(other.site, site) || other.site == site)&&(identical(other.equipment, equipment) || other.equipment == equipment)&&(identical(other.report, report) || other.report == report)&&const DeepCollectionEquality().equals(other._reportFields, _reportFields)&&const DeepCollectionEquality().equals(other._parts, _parts)&&(identical(other.partsTotal, partsTotal) || other.partsTotal == partsTotal)&&(identical(other.partsProductLine, partsProductLine) || other.partsProductLine == partsProductLine)&&const DeepCollectionEquality().equals(other._photos, _photos)&&(identical(other.signature, signature) || other.signature == signature)&&(identical(other.technicianSignature, technicianSignature) || other.technicianSignature == technicianSignature)&&const DeepCollectionEquality().equals(other._subJobOptions, _subJobOptions)&&(identical(other.subJobRequired, subJobRequired) || other.subJobRequired == subJobRequired)&&(identical(other.workLocationSuggestion, workLocationSuggestion) || other.workLocationSuggestion == workLocationSuggestion)&&(identical(other.billing, billing) || other.billing == billing)&&(identical(other.messagesCount, messagesCount) || other.messagesCount == messagesCount)&&const DeepCollectionEquality().equals(other._timeline, _timeline)&&(identical(other.actions, actions) || other.actions == actions));
}


@override
int get hashCode => Object.hashAll([runtimeType,job,problemDescription,requestedDate,expectedDurationMinutes,dispatchedAt,arrivedAt,startedAt,pausedAt,pauseReason,completedAt,jobTypeName,requiresSignature,customer,site,equipment,report,const DeepCollectionEquality().hash(_reportFields),const DeepCollectionEquality().hash(_parts),partsTotal,partsProductLine,const DeepCollectionEquality().hash(_photos),signature,technicianSignature,const DeepCollectionEquality().hash(_subJobOptions),subJobRequired,workLocationSuggestion,billing,messagesCount,const DeepCollectionEquality().hash(_timeline),actions]);

@override
String toString() {
  return 'JobDetail(job: $job, problemDescription: $problemDescription, requestedDate: $requestedDate, expectedDurationMinutes: $expectedDurationMinutes, dispatchedAt: $dispatchedAt, arrivedAt: $arrivedAt, startedAt: $startedAt, pausedAt: $pausedAt, pauseReason: $pauseReason, completedAt: $completedAt, jobTypeName: $jobTypeName, requiresSignature: $requiresSignature, customer: $customer, site: $site, equipment: $equipment, report: $report, reportFields: $reportFields, parts: $parts, partsTotal: $partsTotal, partsProductLine: $partsProductLine, photos: $photos, signature: $signature, technicianSignature: $technicianSignature, subJobOptions: $subJobOptions, subJobRequired: $subJobRequired, workLocationSuggestion: $workLocationSuggestion, billing: $billing, messagesCount: $messagesCount, timeline: $timeline, actions: $actions)';
}


}

/// @nodoc
abstract mixin class _$JobDetailCopyWith<$Res> implements $JobDetailCopyWith<$Res> {
  factory _$JobDetailCopyWith(_JobDetail value, $Res Function(_JobDetail) _then) = __$JobDetailCopyWithImpl;
@override @useResult
$Res call({
 Job job, String? problemDescription, DateTime? requestedDate, int? expectedDurationMinutes, DateTime? dispatchedAt, DateTime? arrivedAt, DateTime? startedAt, DateTime? pausedAt, String? pauseReason, DateTime? completedAt, String? jobTypeName, bool requiresSignature, CustomerInfo customer, SiteInfo site, EquipmentInfo? equipment, JobReport report, List<ReportField> reportFields, List<JobPart> parts, double? partsTotal, String? partsProductLine, List<JobPhoto> photos, SignatureInfo? signature, SignatureInfo? technicianSignature, List<SubJobOption> subJobOptions, bool subJobRequired, String? workLocationSuggestion, BillingInfo? billing, int messagesCount, List<TimelineEvent> timeline, JobActions actions
});


@override $JobCopyWith<$Res> get job;@override $CustomerInfoCopyWith<$Res> get customer;@override $SiteInfoCopyWith<$Res> get site;@override $EquipmentInfoCopyWith<$Res>? get equipment;@override $JobReportCopyWith<$Res> get report;@override $BillingInfoCopyWith<$Res>? get billing;@override $JobActionsCopyWith<$Res> get actions;

}
/// @nodoc
class __$JobDetailCopyWithImpl<$Res>
    implements _$JobDetailCopyWith<$Res> {
  __$JobDetailCopyWithImpl(this._self, this._then);

  final _JobDetail _self;
  final $Res Function(_JobDetail) _then;

/// Create a copy of JobDetail
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? job = null,Object? problemDescription = freezed,Object? requestedDate = freezed,Object? expectedDurationMinutes = freezed,Object? dispatchedAt = freezed,Object? arrivedAt = freezed,Object? startedAt = freezed,Object? pausedAt = freezed,Object? pauseReason = freezed,Object? completedAt = freezed,Object? jobTypeName = freezed,Object? requiresSignature = null,Object? customer = null,Object? site = null,Object? equipment = freezed,Object? report = null,Object? reportFields = null,Object? parts = null,Object? partsTotal = freezed,Object? partsProductLine = freezed,Object? photos = null,Object? signature = freezed,Object? technicianSignature = freezed,Object? subJobOptions = null,Object? subJobRequired = null,Object? workLocationSuggestion = freezed,Object? billing = freezed,Object? messagesCount = null,Object? timeline = null,Object? actions = null,}) {
  return _then(_JobDetail(
job: null == job ? _self.job : job // ignore: cast_nullable_to_non_nullable
as Job,problemDescription: freezed == problemDescription ? _self.problemDescription : problemDescription // ignore: cast_nullable_to_non_nullable
as String?,requestedDate: freezed == requestedDate ? _self.requestedDate : requestedDate // ignore: cast_nullable_to_non_nullable
as DateTime?,expectedDurationMinutes: freezed == expectedDurationMinutes ? _self.expectedDurationMinutes : expectedDurationMinutes // ignore: cast_nullable_to_non_nullable
as int?,dispatchedAt: freezed == dispatchedAt ? _self.dispatchedAt : dispatchedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,arrivedAt: freezed == arrivedAt ? _self.arrivedAt : arrivedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,startedAt: freezed == startedAt ? _self.startedAt : startedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,pausedAt: freezed == pausedAt ? _self.pausedAt : pausedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,pauseReason: freezed == pauseReason ? _self.pauseReason : pauseReason // ignore: cast_nullable_to_non_nullable
as String?,completedAt: freezed == completedAt ? _self.completedAt : completedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,jobTypeName: freezed == jobTypeName ? _self.jobTypeName : jobTypeName // ignore: cast_nullable_to_non_nullable
as String?,requiresSignature: null == requiresSignature ? _self.requiresSignature : requiresSignature // ignore: cast_nullable_to_non_nullable
as bool,customer: null == customer ? _self.customer : customer // ignore: cast_nullable_to_non_nullable
as CustomerInfo,site: null == site ? _self.site : site // ignore: cast_nullable_to_non_nullable
as SiteInfo,equipment: freezed == equipment ? _self.equipment : equipment // ignore: cast_nullable_to_non_nullable
as EquipmentInfo?,report: null == report ? _self.report : report // ignore: cast_nullable_to_non_nullable
as JobReport,reportFields: null == reportFields ? _self._reportFields : reportFields // ignore: cast_nullable_to_non_nullable
as List<ReportField>,parts: null == parts ? _self._parts : parts // ignore: cast_nullable_to_non_nullable
as List<JobPart>,partsTotal: freezed == partsTotal ? _self.partsTotal : partsTotal // ignore: cast_nullable_to_non_nullable
as double?,partsProductLine: freezed == partsProductLine ? _self.partsProductLine : partsProductLine // ignore: cast_nullable_to_non_nullable
as String?,photos: null == photos ? _self._photos : photos // ignore: cast_nullable_to_non_nullable
as List<JobPhoto>,signature: freezed == signature ? _self.signature : signature // ignore: cast_nullable_to_non_nullable
as SignatureInfo?,technicianSignature: freezed == technicianSignature ? _self.technicianSignature : technicianSignature // ignore: cast_nullable_to_non_nullable
as SignatureInfo?,subJobOptions: null == subJobOptions ? _self._subJobOptions : subJobOptions // ignore: cast_nullable_to_non_nullable
as List<SubJobOption>,subJobRequired: null == subJobRequired ? _self.subJobRequired : subJobRequired // ignore: cast_nullable_to_non_nullable
as bool,workLocationSuggestion: freezed == workLocationSuggestion ? _self.workLocationSuggestion : workLocationSuggestion // ignore: cast_nullable_to_non_nullable
as String?,billing: freezed == billing ? _self.billing : billing // ignore: cast_nullable_to_non_nullable
as BillingInfo?,messagesCount: null == messagesCount ? _self.messagesCount : messagesCount // ignore: cast_nullable_to_non_nullable
as int,timeline: null == timeline ? _self._timeline : timeline // ignore: cast_nullable_to_non_nullable
as List<TimelineEvent>,actions: null == actions ? _self.actions : actions // ignore: cast_nullable_to_non_nullable
as JobActions,
  ));
}

/// Create a copy of JobDetail
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$JobCopyWith<$Res> get job {
  
  return $JobCopyWith<$Res>(_self.job, (value) {
    return _then(_self.copyWith(job: value));
  });
}/// Create a copy of JobDetail
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CustomerInfoCopyWith<$Res> get customer {
  
  return $CustomerInfoCopyWith<$Res>(_self.customer, (value) {
    return _then(_self.copyWith(customer: value));
  });
}/// Create a copy of JobDetail
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SiteInfoCopyWith<$Res> get site {
  
  return $SiteInfoCopyWith<$Res>(_self.site, (value) {
    return _then(_self.copyWith(site: value));
  });
}/// Create a copy of JobDetail
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$EquipmentInfoCopyWith<$Res>? get equipment {
    if (_self.equipment == null) {
    return null;
  }

  return $EquipmentInfoCopyWith<$Res>(_self.equipment!, (value) {
    return _then(_self.copyWith(equipment: value));
  });
}/// Create a copy of JobDetail
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$JobReportCopyWith<$Res> get report {
  
  return $JobReportCopyWith<$Res>(_self.report, (value) {
    return _then(_self.copyWith(report: value));
  });
}/// Create a copy of JobDetail
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BillingInfoCopyWith<$Res>? get billing {
    if (_self.billing == null) {
    return null;
  }

  return $BillingInfoCopyWith<$Res>(_self.billing!, (value) {
    return _then(_self.copyWith(billing: value));
  });
}/// Create a copy of JobDetail
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$JobActionsCopyWith<$Res> get actions {
  
  return $JobActionsCopyWith<$Res>(_self.actions, (value) {
    return _then(_self.copyWith(actions: value));
  });
}
}

/// @nodoc
mixin _$CustomerInfo {

 String? get company; String? get name; String? get phone; String? get contact;
/// Create a copy of CustomerInfo
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CustomerInfoCopyWith<CustomerInfo> get copyWith => _$CustomerInfoCopyWithImpl<CustomerInfo>(this as CustomerInfo, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CustomerInfo&&(identical(other.company, company) || other.company == company)&&(identical(other.name, name) || other.name == name)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.contact, contact) || other.contact == contact));
}


@override
int get hashCode => Object.hash(runtimeType,company,name,phone,contact);

@override
String toString() {
  return 'CustomerInfo(company: $company, name: $name, phone: $phone, contact: $contact)';
}


}

/// @nodoc
abstract mixin class $CustomerInfoCopyWith<$Res>  {
  factory $CustomerInfoCopyWith(CustomerInfo value, $Res Function(CustomerInfo) _then) = _$CustomerInfoCopyWithImpl;
@useResult
$Res call({
 String? company, String? name, String? phone, String? contact
});




}
/// @nodoc
class _$CustomerInfoCopyWithImpl<$Res>
    implements $CustomerInfoCopyWith<$Res> {
  _$CustomerInfoCopyWithImpl(this._self, this._then);

  final CustomerInfo _self;
  final $Res Function(CustomerInfo) _then;

/// Create a copy of CustomerInfo
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? company = freezed,Object? name = freezed,Object? phone = freezed,Object? contact = freezed,}) {
  return _then(_self.copyWith(
company: freezed == company ? _self.company : company // ignore: cast_nullable_to_non_nullable
as String?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,contact: freezed == contact ? _self.contact : contact // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [CustomerInfo].
extension CustomerInfoPatterns on CustomerInfo {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CustomerInfo value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CustomerInfo() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CustomerInfo value)  $default,){
final _that = this;
switch (_that) {
case _CustomerInfo():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CustomerInfo value)?  $default,){
final _that = this;
switch (_that) {
case _CustomerInfo() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? company,  String? name,  String? phone,  String? contact)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CustomerInfo() when $default != null:
return $default(_that.company,_that.name,_that.phone,_that.contact);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? company,  String? name,  String? phone,  String? contact)  $default,) {final _that = this;
switch (_that) {
case _CustomerInfo():
return $default(_that.company,_that.name,_that.phone,_that.contact);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? company,  String? name,  String? phone,  String? contact)?  $default,) {final _that = this;
switch (_that) {
case _CustomerInfo() when $default != null:
return $default(_that.company,_that.name,_that.phone,_that.contact);case _:
  return null;

}
}

}

/// @nodoc


class _CustomerInfo extends CustomerInfo {
  const _CustomerInfo({this.company, this.name, this.phone, this.contact}): super._();
  

@override final  String? company;
@override final  String? name;
@override final  String? phone;
@override final  String? contact;

/// Create a copy of CustomerInfo
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CustomerInfoCopyWith<_CustomerInfo> get copyWith => __$CustomerInfoCopyWithImpl<_CustomerInfo>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CustomerInfo&&(identical(other.company, company) || other.company == company)&&(identical(other.name, name) || other.name == name)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.contact, contact) || other.contact == contact));
}


@override
int get hashCode => Object.hash(runtimeType,company,name,phone,contact);

@override
String toString() {
  return 'CustomerInfo(company: $company, name: $name, phone: $phone, contact: $contact)';
}


}

/// @nodoc
abstract mixin class _$CustomerInfoCopyWith<$Res> implements $CustomerInfoCopyWith<$Res> {
  factory _$CustomerInfoCopyWith(_CustomerInfo value, $Res Function(_CustomerInfo) _then) = __$CustomerInfoCopyWithImpl;
@override @useResult
$Res call({
 String? company, String? name, String? phone, String? contact
});




}
/// @nodoc
class __$CustomerInfoCopyWithImpl<$Res>
    implements _$CustomerInfoCopyWith<$Res> {
  __$CustomerInfoCopyWithImpl(this._self, this._then);

  final _CustomerInfo _self;
  final $Res Function(_CustomerInfo) _then;

/// Create a copy of CustomerInfo
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? company = freezed,Object? name = freezed,Object? phone = freezed,Object? contact = freezed,}) {
  return _then(_CustomerInfo(
company: freezed == company ? _self.company : company // ignore: cast_nullable_to_non_nullable
as String?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,contact: freezed == contact ? _self.contact : contact // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$SiteInfo {

 String? get name; String? get address; String? get town; double? get latitude; double? get longitude; String? get notes; String? get mapsUrl;
/// Create a copy of SiteInfo
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SiteInfoCopyWith<SiteInfo> get copyWith => _$SiteInfoCopyWithImpl<SiteInfo>(this as SiteInfo, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SiteInfo&&(identical(other.name, name) || other.name == name)&&(identical(other.address, address) || other.address == address)&&(identical(other.town, town) || other.town == town)&&(identical(other.latitude, latitude) || other.latitude == latitude)&&(identical(other.longitude, longitude) || other.longitude == longitude)&&(identical(other.notes, notes) || other.notes == notes)&&(identical(other.mapsUrl, mapsUrl) || other.mapsUrl == mapsUrl));
}


@override
int get hashCode => Object.hash(runtimeType,name,address,town,latitude,longitude,notes,mapsUrl);

@override
String toString() {
  return 'SiteInfo(name: $name, address: $address, town: $town, latitude: $latitude, longitude: $longitude, notes: $notes, mapsUrl: $mapsUrl)';
}


}

/// @nodoc
abstract mixin class $SiteInfoCopyWith<$Res>  {
  factory $SiteInfoCopyWith(SiteInfo value, $Res Function(SiteInfo) _then) = _$SiteInfoCopyWithImpl;
@useResult
$Res call({
 String? name, String? address, String? town, double? latitude, double? longitude, String? notes, String? mapsUrl
});




}
/// @nodoc
class _$SiteInfoCopyWithImpl<$Res>
    implements $SiteInfoCopyWith<$Res> {
  _$SiteInfoCopyWithImpl(this._self, this._then);

  final SiteInfo _self;
  final $Res Function(SiteInfo) _then;

/// Create a copy of SiteInfo
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = freezed,Object? address = freezed,Object? town = freezed,Object? latitude = freezed,Object? longitude = freezed,Object? notes = freezed,Object? mapsUrl = freezed,}) {
  return _then(_self.copyWith(
name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,address: freezed == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String?,town: freezed == town ? _self.town : town // ignore: cast_nullable_to_non_nullable
as String?,latitude: freezed == latitude ? _self.latitude : latitude // ignore: cast_nullable_to_non_nullable
as double?,longitude: freezed == longitude ? _self.longitude : longitude // ignore: cast_nullable_to_non_nullable
as double?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,mapsUrl: freezed == mapsUrl ? _self.mapsUrl : mapsUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [SiteInfo].
extension SiteInfoPatterns on SiteInfo {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SiteInfo value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SiteInfo() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SiteInfo value)  $default,){
final _that = this;
switch (_that) {
case _SiteInfo():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SiteInfo value)?  $default,){
final _that = this;
switch (_that) {
case _SiteInfo() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? name,  String? address,  String? town,  double? latitude,  double? longitude,  String? notes,  String? mapsUrl)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SiteInfo() when $default != null:
return $default(_that.name,_that.address,_that.town,_that.latitude,_that.longitude,_that.notes,_that.mapsUrl);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? name,  String? address,  String? town,  double? latitude,  double? longitude,  String? notes,  String? mapsUrl)  $default,) {final _that = this;
switch (_that) {
case _SiteInfo():
return $default(_that.name,_that.address,_that.town,_that.latitude,_that.longitude,_that.notes,_that.mapsUrl);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? name,  String? address,  String? town,  double? latitude,  double? longitude,  String? notes,  String? mapsUrl)?  $default,) {final _that = this;
switch (_that) {
case _SiteInfo() when $default != null:
return $default(_that.name,_that.address,_that.town,_that.latitude,_that.longitude,_that.notes,_that.mapsUrl);case _:
  return null;

}
}

}

/// @nodoc


class _SiteInfo extends SiteInfo {
  const _SiteInfo({this.name, this.address, this.town, this.latitude, this.longitude, this.notes, this.mapsUrl}): super._();
  

@override final  String? name;
@override final  String? address;
@override final  String? town;
@override final  double? latitude;
@override final  double? longitude;
@override final  String? notes;
@override final  String? mapsUrl;

/// Create a copy of SiteInfo
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SiteInfoCopyWith<_SiteInfo> get copyWith => __$SiteInfoCopyWithImpl<_SiteInfo>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SiteInfo&&(identical(other.name, name) || other.name == name)&&(identical(other.address, address) || other.address == address)&&(identical(other.town, town) || other.town == town)&&(identical(other.latitude, latitude) || other.latitude == latitude)&&(identical(other.longitude, longitude) || other.longitude == longitude)&&(identical(other.notes, notes) || other.notes == notes)&&(identical(other.mapsUrl, mapsUrl) || other.mapsUrl == mapsUrl));
}


@override
int get hashCode => Object.hash(runtimeType,name,address,town,latitude,longitude,notes,mapsUrl);

@override
String toString() {
  return 'SiteInfo(name: $name, address: $address, town: $town, latitude: $latitude, longitude: $longitude, notes: $notes, mapsUrl: $mapsUrl)';
}


}

/// @nodoc
abstract mixin class _$SiteInfoCopyWith<$Res> implements $SiteInfoCopyWith<$Res> {
  factory _$SiteInfoCopyWith(_SiteInfo value, $Res Function(_SiteInfo) _then) = __$SiteInfoCopyWithImpl;
@override @useResult
$Res call({
 String? name, String? address, String? town, double? latitude, double? longitude, String? notes, String? mapsUrl
});




}
/// @nodoc
class __$SiteInfoCopyWithImpl<$Res>
    implements _$SiteInfoCopyWith<$Res> {
  __$SiteInfoCopyWithImpl(this._self, this._then);

  final _SiteInfo _self;
  final $Res Function(_SiteInfo) _then;

/// Create a copy of SiteInfo
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = freezed,Object? address = freezed,Object? town = freezed,Object? latitude = freezed,Object? longitude = freezed,Object? notes = freezed,Object? mapsUrl = freezed,}) {
  return _then(_SiteInfo(
name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,address: freezed == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String?,town: freezed == town ? _self.town : town // ignore: cast_nullable_to_non_nullable
as String?,latitude: freezed == latitude ? _self.latitude : latitude // ignore: cast_nullable_to_non_nullable
as double?,longitude: freezed == longitude ? _self.longitude : longitude // ignore: cast_nullable_to_non_nullable
as double?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,mapsUrl: freezed == mapsUrl ? _self.mapsUrl : mapsUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$EquipmentInfo {

 String? get name; String? get serialNumber; String? get model; String? get manufacturer; String? get productLine;
/// Create a copy of EquipmentInfo
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EquipmentInfoCopyWith<EquipmentInfo> get copyWith => _$EquipmentInfoCopyWithImpl<EquipmentInfo>(this as EquipmentInfo, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EquipmentInfo&&(identical(other.name, name) || other.name == name)&&(identical(other.serialNumber, serialNumber) || other.serialNumber == serialNumber)&&(identical(other.model, model) || other.model == model)&&(identical(other.manufacturer, manufacturer) || other.manufacturer == manufacturer)&&(identical(other.productLine, productLine) || other.productLine == productLine));
}


@override
int get hashCode => Object.hash(runtimeType,name,serialNumber,model,manufacturer,productLine);

@override
String toString() {
  return 'EquipmentInfo(name: $name, serialNumber: $serialNumber, model: $model, manufacturer: $manufacturer, productLine: $productLine)';
}


}

/// @nodoc
abstract mixin class $EquipmentInfoCopyWith<$Res>  {
  factory $EquipmentInfoCopyWith(EquipmentInfo value, $Res Function(EquipmentInfo) _then) = _$EquipmentInfoCopyWithImpl;
@useResult
$Res call({
 String? name, String? serialNumber, String? model, String? manufacturer, String? productLine
});




}
/// @nodoc
class _$EquipmentInfoCopyWithImpl<$Res>
    implements $EquipmentInfoCopyWith<$Res> {
  _$EquipmentInfoCopyWithImpl(this._self, this._then);

  final EquipmentInfo _self;
  final $Res Function(EquipmentInfo) _then;

/// Create a copy of EquipmentInfo
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = freezed,Object? serialNumber = freezed,Object? model = freezed,Object? manufacturer = freezed,Object? productLine = freezed,}) {
  return _then(_self.copyWith(
name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,serialNumber: freezed == serialNumber ? _self.serialNumber : serialNumber // ignore: cast_nullable_to_non_nullable
as String?,model: freezed == model ? _self.model : model // ignore: cast_nullable_to_non_nullable
as String?,manufacturer: freezed == manufacturer ? _self.manufacturer : manufacturer // ignore: cast_nullable_to_non_nullable
as String?,productLine: freezed == productLine ? _self.productLine : productLine // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [EquipmentInfo].
extension EquipmentInfoPatterns on EquipmentInfo {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _EquipmentInfo value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _EquipmentInfo() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _EquipmentInfo value)  $default,){
final _that = this;
switch (_that) {
case _EquipmentInfo():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _EquipmentInfo value)?  $default,){
final _that = this;
switch (_that) {
case _EquipmentInfo() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? name,  String? serialNumber,  String? model,  String? manufacturer,  String? productLine)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _EquipmentInfo() when $default != null:
return $default(_that.name,_that.serialNumber,_that.model,_that.manufacturer,_that.productLine);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? name,  String? serialNumber,  String? model,  String? manufacturer,  String? productLine)  $default,) {final _that = this;
switch (_that) {
case _EquipmentInfo():
return $default(_that.name,_that.serialNumber,_that.model,_that.manufacturer,_that.productLine);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? name,  String? serialNumber,  String? model,  String? manufacturer,  String? productLine)?  $default,) {final _that = this;
switch (_that) {
case _EquipmentInfo() when $default != null:
return $default(_that.name,_that.serialNumber,_that.model,_that.manufacturer,_that.productLine);case _:
  return null;

}
}

}

/// @nodoc


class _EquipmentInfo implements EquipmentInfo {
  const _EquipmentInfo({this.name, this.serialNumber, this.model, this.manufacturer, this.productLine});
  

@override final  String? name;
@override final  String? serialNumber;
@override final  String? model;
@override final  String? manufacturer;
@override final  String? productLine;

/// Create a copy of EquipmentInfo
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$EquipmentInfoCopyWith<_EquipmentInfo> get copyWith => __$EquipmentInfoCopyWithImpl<_EquipmentInfo>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _EquipmentInfo&&(identical(other.name, name) || other.name == name)&&(identical(other.serialNumber, serialNumber) || other.serialNumber == serialNumber)&&(identical(other.model, model) || other.model == model)&&(identical(other.manufacturer, manufacturer) || other.manufacturer == manufacturer)&&(identical(other.productLine, productLine) || other.productLine == productLine));
}


@override
int get hashCode => Object.hash(runtimeType,name,serialNumber,model,manufacturer,productLine);

@override
String toString() {
  return 'EquipmentInfo(name: $name, serialNumber: $serialNumber, model: $model, manufacturer: $manufacturer, productLine: $productLine)';
}


}

/// @nodoc
abstract mixin class _$EquipmentInfoCopyWith<$Res> implements $EquipmentInfoCopyWith<$Res> {
  factory _$EquipmentInfoCopyWith(_EquipmentInfo value, $Res Function(_EquipmentInfo) _then) = __$EquipmentInfoCopyWithImpl;
@override @useResult
$Res call({
 String? name, String? serialNumber, String? model, String? manufacturer, String? productLine
});




}
/// @nodoc
class __$EquipmentInfoCopyWithImpl<$Res>
    implements _$EquipmentInfoCopyWith<$Res> {
  __$EquipmentInfoCopyWithImpl(this._self, this._then);

  final _EquipmentInfo _self;
  final $Res Function(_EquipmentInfo) _then;

/// Create a copy of EquipmentInfo
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = freezed,Object? serialNumber = freezed,Object? model = freezed,Object? manufacturer = freezed,Object? productLine = freezed,}) {
  return _then(_EquipmentInfo(
name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,serialNumber: freezed == serialNumber ? _self.serialNumber : serialNumber // ignore: cast_nullable_to_non_nullable
as String?,model: freezed == model ? _self.model : model // ignore: cast_nullable_to_non_nullable
as String?,manufacturer: freezed == manufacturer ? _self.manufacturer : manufacturer // ignore: cast_nullable_to_non_nullable
as String?,productLine: freezed == productLine ? _self.productLine : productLine // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$JobReport {

 String? get technicianNotes; String? get technicianRecommendation; String? get customerComments; int? get travelMinutes; int? get workMinutes; int? get breakMinutes;/// Saved sub job (`report.sub_job_id`).
 String? get subJobId;/// Saved work location (`report.work_location`).
 String? get workLocation; double? get workLatitude; double? get workLongitude;
/// Create a copy of JobReport
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$JobReportCopyWith<JobReport> get copyWith => _$JobReportCopyWithImpl<JobReport>(this as JobReport, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is JobReport&&(identical(other.technicianNotes, technicianNotes) || other.technicianNotes == technicianNotes)&&(identical(other.technicianRecommendation, technicianRecommendation) || other.technicianRecommendation == technicianRecommendation)&&(identical(other.customerComments, customerComments) || other.customerComments == customerComments)&&(identical(other.travelMinutes, travelMinutes) || other.travelMinutes == travelMinutes)&&(identical(other.workMinutes, workMinutes) || other.workMinutes == workMinutes)&&(identical(other.breakMinutes, breakMinutes) || other.breakMinutes == breakMinutes)&&(identical(other.subJobId, subJobId) || other.subJobId == subJobId)&&(identical(other.workLocation, workLocation) || other.workLocation == workLocation)&&(identical(other.workLatitude, workLatitude) || other.workLatitude == workLatitude)&&(identical(other.workLongitude, workLongitude) || other.workLongitude == workLongitude));
}


@override
int get hashCode => Object.hash(runtimeType,technicianNotes,technicianRecommendation,customerComments,travelMinutes,workMinutes,breakMinutes,subJobId,workLocation,workLatitude,workLongitude);

@override
String toString() {
  return 'JobReport(technicianNotes: $technicianNotes, technicianRecommendation: $technicianRecommendation, customerComments: $customerComments, travelMinutes: $travelMinutes, workMinutes: $workMinutes, breakMinutes: $breakMinutes, subJobId: $subJobId, workLocation: $workLocation, workLatitude: $workLatitude, workLongitude: $workLongitude)';
}


}

/// @nodoc
abstract mixin class $JobReportCopyWith<$Res>  {
  factory $JobReportCopyWith(JobReport value, $Res Function(JobReport) _then) = _$JobReportCopyWithImpl;
@useResult
$Res call({
 String? technicianNotes, String? technicianRecommendation, String? customerComments, int? travelMinutes, int? workMinutes, int? breakMinutes, String? subJobId, String? workLocation, double? workLatitude, double? workLongitude
});




}
/// @nodoc
class _$JobReportCopyWithImpl<$Res>
    implements $JobReportCopyWith<$Res> {
  _$JobReportCopyWithImpl(this._self, this._then);

  final JobReport _self;
  final $Res Function(JobReport) _then;

/// Create a copy of JobReport
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? technicianNotes = freezed,Object? technicianRecommendation = freezed,Object? customerComments = freezed,Object? travelMinutes = freezed,Object? workMinutes = freezed,Object? breakMinutes = freezed,Object? subJobId = freezed,Object? workLocation = freezed,Object? workLatitude = freezed,Object? workLongitude = freezed,}) {
  return _then(_self.copyWith(
technicianNotes: freezed == technicianNotes ? _self.technicianNotes : technicianNotes // ignore: cast_nullable_to_non_nullable
as String?,technicianRecommendation: freezed == technicianRecommendation ? _self.technicianRecommendation : technicianRecommendation // ignore: cast_nullable_to_non_nullable
as String?,customerComments: freezed == customerComments ? _self.customerComments : customerComments // ignore: cast_nullable_to_non_nullable
as String?,travelMinutes: freezed == travelMinutes ? _self.travelMinutes : travelMinutes // ignore: cast_nullable_to_non_nullable
as int?,workMinutes: freezed == workMinutes ? _self.workMinutes : workMinutes // ignore: cast_nullable_to_non_nullable
as int?,breakMinutes: freezed == breakMinutes ? _self.breakMinutes : breakMinutes // ignore: cast_nullable_to_non_nullable
as int?,subJobId: freezed == subJobId ? _self.subJobId : subJobId // ignore: cast_nullable_to_non_nullable
as String?,workLocation: freezed == workLocation ? _self.workLocation : workLocation // ignore: cast_nullable_to_non_nullable
as String?,workLatitude: freezed == workLatitude ? _self.workLatitude : workLatitude // ignore: cast_nullable_to_non_nullable
as double?,workLongitude: freezed == workLongitude ? _self.workLongitude : workLongitude // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}

}


/// Adds pattern-matching-related methods to [JobReport].
extension JobReportPatterns on JobReport {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _JobReport value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _JobReport() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _JobReport value)  $default,){
final _that = this;
switch (_that) {
case _JobReport():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _JobReport value)?  $default,){
final _that = this;
switch (_that) {
case _JobReport() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? technicianNotes,  String? technicianRecommendation,  String? customerComments,  int? travelMinutes,  int? workMinutes,  int? breakMinutes,  String? subJobId,  String? workLocation,  double? workLatitude,  double? workLongitude)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _JobReport() when $default != null:
return $default(_that.technicianNotes,_that.technicianRecommendation,_that.customerComments,_that.travelMinutes,_that.workMinutes,_that.breakMinutes,_that.subJobId,_that.workLocation,_that.workLatitude,_that.workLongitude);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? technicianNotes,  String? technicianRecommendation,  String? customerComments,  int? travelMinutes,  int? workMinutes,  int? breakMinutes,  String? subJobId,  String? workLocation,  double? workLatitude,  double? workLongitude)  $default,) {final _that = this;
switch (_that) {
case _JobReport():
return $default(_that.technicianNotes,_that.technicianRecommendation,_that.customerComments,_that.travelMinutes,_that.workMinutes,_that.breakMinutes,_that.subJobId,_that.workLocation,_that.workLatitude,_that.workLongitude);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? technicianNotes,  String? technicianRecommendation,  String? customerComments,  int? travelMinutes,  int? workMinutes,  int? breakMinutes,  String? subJobId,  String? workLocation,  double? workLatitude,  double? workLongitude)?  $default,) {final _that = this;
switch (_that) {
case _JobReport() when $default != null:
return $default(_that.technicianNotes,_that.technicianRecommendation,_that.customerComments,_that.travelMinutes,_that.workMinutes,_that.breakMinutes,_that.subJobId,_that.workLocation,_that.workLatitude,_that.workLongitude);case _:
  return null;

}
}

}

/// @nodoc


class _JobReport extends JobReport {
  const _JobReport({this.technicianNotes, this.technicianRecommendation, this.customerComments, this.travelMinutes, this.workMinutes, this.breakMinutes, this.subJobId, this.workLocation, this.workLatitude, this.workLongitude}): super._();
  

@override final  String? technicianNotes;
@override final  String? technicianRecommendation;
@override final  String? customerComments;
@override final  int? travelMinutes;
@override final  int? workMinutes;
@override final  int? breakMinutes;
/// Saved sub job (`report.sub_job_id`).
@override final  String? subJobId;
/// Saved work location (`report.work_location`).
@override final  String? workLocation;
@override final  double? workLatitude;
@override final  double? workLongitude;

/// Create a copy of JobReport
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$JobReportCopyWith<_JobReport> get copyWith => __$JobReportCopyWithImpl<_JobReport>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _JobReport&&(identical(other.technicianNotes, technicianNotes) || other.technicianNotes == technicianNotes)&&(identical(other.technicianRecommendation, technicianRecommendation) || other.technicianRecommendation == technicianRecommendation)&&(identical(other.customerComments, customerComments) || other.customerComments == customerComments)&&(identical(other.travelMinutes, travelMinutes) || other.travelMinutes == travelMinutes)&&(identical(other.workMinutes, workMinutes) || other.workMinutes == workMinutes)&&(identical(other.breakMinutes, breakMinutes) || other.breakMinutes == breakMinutes)&&(identical(other.subJobId, subJobId) || other.subJobId == subJobId)&&(identical(other.workLocation, workLocation) || other.workLocation == workLocation)&&(identical(other.workLatitude, workLatitude) || other.workLatitude == workLatitude)&&(identical(other.workLongitude, workLongitude) || other.workLongitude == workLongitude));
}


@override
int get hashCode => Object.hash(runtimeType,technicianNotes,technicianRecommendation,customerComments,travelMinutes,workMinutes,breakMinutes,subJobId,workLocation,workLatitude,workLongitude);

@override
String toString() {
  return 'JobReport(technicianNotes: $technicianNotes, technicianRecommendation: $technicianRecommendation, customerComments: $customerComments, travelMinutes: $travelMinutes, workMinutes: $workMinutes, breakMinutes: $breakMinutes, subJobId: $subJobId, workLocation: $workLocation, workLatitude: $workLatitude, workLongitude: $workLongitude)';
}


}

/// @nodoc
abstract mixin class _$JobReportCopyWith<$Res> implements $JobReportCopyWith<$Res> {
  factory _$JobReportCopyWith(_JobReport value, $Res Function(_JobReport) _then) = __$JobReportCopyWithImpl;
@override @useResult
$Res call({
 String? technicianNotes, String? technicianRecommendation, String? customerComments, int? travelMinutes, int? workMinutes, int? breakMinutes, String? subJobId, String? workLocation, double? workLatitude, double? workLongitude
});




}
/// @nodoc
class __$JobReportCopyWithImpl<$Res>
    implements _$JobReportCopyWith<$Res> {
  __$JobReportCopyWithImpl(this._self, this._then);

  final _JobReport _self;
  final $Res Function(_JobReport) _then;

/// Create a copy of JobReport
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? technicianNotes = freezed,Object? technicianRecommendation = freezed,Object? customerComments = freezed,Object? travelMinutes = freezed,Object? workMinutes = freezed,Object? breakMinutes = freezed,Object? subJobId = freezed,Object? workLocation = freezed,Object? workLatitude = freezed,Object? workLongitude = freezed,}) {
  return _then(_JobReport(
technicianNotes: freezed == technicianNotes ? _self.technicianNotes : technicianNotes // ignore: cast_nullable_to_non_nullable
as String?,technicianRecommendation: freezed == technicianRecommendation ? _self.technicianRecommendation : technicianRecommendation // ignore: cast_nullable_to_non_nullable
as String?,customerComments: freezed == customerComments ? _self.customerComments : customerComments // ignore: cast_nullable_to_non_nullable
as String?,travelMinutes: freezed == travelMinutes ? _self.travelMinutes : travelMinutes // ignore: cast_nullable_to_non_nullable
as int?,workMinutes: freezed == workMinutes ? _self.workMinutes : workMinutes // ignore: cast_nullable_to_non_nullable
as int?,breakMinutes: freezed == breakMinutes ? _self.breakMinutes : breakMinutes // ignore: cast_nullable_to_non_nullable
as int?,subJobId: freezed == subJobId ? _self.subJobId : subJobId // ignore: cast_nullable_to_non_nullable
as String?,workLocation: freezed == workLocation ? _self.workLocation : workLocation // ignore: cast_nullable_to_non_nullable
as String?,workLatitude: freezed == workLatitude ? _self.workLatitude : workLatitude // ignore: cast_nullable_to_non_nullable
as double?,workLongitude: freezed == workLongitude ? _self.workLongitude : workLongitude // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}


}

/// @nodoc
mixin _$TimelineEvent {

 String? get status; String? get label; DateTime? get at; String? get by; String? get note;
/// Create a copy of TimelineEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TimelineEventCopyWith<TimelineEvent> get copyWith => _$TimelineEventCopyWithImpl<TimelineEvent>(this as TimelineEvent, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TimelineEvent&&(identical(other.status, status) || other.status == status)&&(identical(other.label, label) || other.label == label)&&(identical(other.at, at) || other.at == at)&&(identical(other.by, by) || other.by == by)&&(identical(other.note, note) || other.note == note));
}


@override
int get hashCode => Object.hash(runtimeType,status,label,at,by,note);

@override
String toString() {
  return 'TimelineEvent(status: $status, label: $label, at: $at, by: $by, note: $note)';
}


}

/// @nodoc
abstract mixin class $TimelineEventCopyWith<$Res>  {
  factory $TimelineEventCopyWith(TimelineEvent value, $Res Function(TimelineEvent) _then) = _$TimelineEventCopyWithImpl;
@useResult
$Res call({
 String? status, String? label, DateTime? at, String? by, String? note
});




}
/// @nodoc
class _$TimelineEventCopyWithImpl<$Res>
    implements $TimelineEventCopyWith<$Res> {
  _$TimelineEventCopyWithImpl(this._self, this._then);

  final TimelineEvent _self;
  final $Res Function(TimelineEvent) _then;

/// Create a copy of TimelineEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = freezed,Object? label = freezed,Object? at = freezed,Object? by = freezed,Object? note = freezed,}) {
  return _then(_self.copyWith(
status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String?,label: freezed == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String?,at: freezed == at ? _self.at : at // ignore: cast_nullable_to_non_nullable
as DateTime?,by: freezed == by ? _self.by : by // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [TimelineEvent].
extension TimelineEventPatterns on TimelineEvent {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TimelineEvent value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TimelineEvent() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TimelineEvent value)  $default,){
final _that = this;
switch (_that) {
case _TimelineEvent():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TimelineEvent value)?  $default,){
final _that = this;
switch (_that) {
case _TimelineEvent() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? status,  String? label,  DateTime? at,  String? by,  String? note)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TimelineEvent() when $default != null:
return $default(_that.status,_that.label,_that.at,_that.by,_that.note);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? status,  String? label,  DateTime? at,  String? by,  String? note)  $default,) {final _that = this;
switch (_that) {
case _TimelineEvent():
return $default(_that.status,_that.label,_that.at,_that.by,_that.note);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? status,  String? label,  DateTime? at,  String? by,  String? note)?  $default,) {final _that = this;
switch (_that) {
case _TimelineEvent() when $default != null:
return $default(_that.status,_that.label,_that.at,_that.by,_that.note);case _:
  return null;

}
}

}

/// @nodoc


class _TimelineEvent implements TimelineEvent {
  const _TimelineEvent({this.status, this.label, this.at, this.by, this.note});
  

@override final  String? status;
@override final  String? label;
@override final  DateTime? at;
@override final  String? by;
@override final  String? note;

/// Create a copy of TimelineEvent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TimelineEventCopyWith<_TimelineEvent> get copyWith => __$TimelineEventCopyWithImpl<_TimelineEvent>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _TimelineEvent&&(identical(other.status, status) || other.status == status)&&(identical(other.label, label) || other.label == label)&&(identical(other.at, at) || other.at == at)&&(identical(other.by, by) || other.by == by)&&(identical(other.note, note) || other.note == note));
}


@override
int get hashCode => Object.hash(runtimeType,status,label,at,by,note);

@override
String toString() {
  return 'TimelineEvent(status: $status, label: $label, at: $at, by: $by, note: $note)';
}


}

/// @nodoc
abstract mixin class _$TimelineEventCopyWith<$Res> implements $TimelineEventCopyWith<$Res> {
  factory _$TimelineEventCopyWith(_TimelineEvent value, $Res Function(_TimelineEvent) _then) = __$TimelineEventCopyWithImpl;
@override @useResult
$Res call({
 String? status, String? label, DateTime? at, String? by, String? note
});




}
/// @nodoc
class __$TimelineEventCopyWithImpl<$Res>
    implements _$TimelineEventCopyWith<$Res> {
  __$TimelineEventCopyWithImpl(this._self, this._then);

  final _TimelineEvent _self;
  final $Res Function(_TimelineEvent) _then;

/// Create a copy of TimelineEvent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = freezed,Object? label = freezed,Object? at = freezed,Object? by = freezed,Object? note = freezed,}) {
  return _then(_TimelineEvent(
status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String?,label: freezed == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String?,at: freezed == at ? _self.at : at // ignore: cast_nullable_to_non_nullable
as DateTime?,by: freezed == by ? _self.by : by // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$JobActions {

 bool get canStart; bool get canPause; bool get canResume; bool get canSaveReport; bool get canAddParts; bool get canAddPhotos; bool get canComplete; bool get signatureRequired;/// What the server still needs before Complete, `{field: message}`
/// (e.g. `sub_job_id: "Choose the sub job."`). Empty when ready.
 Map<String, String> get missingToComplete;
/// Create a copy of JobActions
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$JobActionsCopyWith<JobActions> get copyWith => _$JobActionsCopyWithImpl<JobActions>(this as JobActions, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is JobActions&&(identical(other.canStart, canStart) || other.canStart == canStart)&&(identical(other.canPause, canPause) || other.canPause == canPause)&&(identical(other.canResume, canResume) || other.canResume == canResume)&&(identical(other.canSaveReport, canSaveReport) || other.canSaveReport == canSaveReport)&&(identical(other.canAddParts, canAddParts) || other.canAddParts == canAddParts)&&(identical(other.canAddPhotos, canAddPhotos) || other.canAddPhotos == canAddPhotos)&&(identical(other.canComplete, canComplete) || other.canComplete == canComplete)&&(identical(other.signatureRequired, signatureRequired) || other.signatureRequired == signatureRequired)&&const DeepCollectionEquality().equals(other.missingToComplete, missingToComplete));
}


@override
int get hashCode => Object.hash(runtimeType,canStart,canPause,canResume,canSaveReport,canAddParts,canAddPhotos,canComplete,signatureRequired,const DeepCollectionEquality().hash(missingToComplete));

@override
String toString() {
  return 'JobActions(canStart: $canStart, canPause: $canPause, canResume: $canResume, canSaveReport: $canSaveReport, canAddParts: $canAddParts, canAddPhotos: $canAddPhotos, canComplete: $canComplete, signatureRequired: $signatureRequired, missingToComplete: $missingToComplete)';
}


}

/// @nodoc
abstract mixin class $JobActionsCopyWith<$Res>  {
  factory $JobActionsCopyWith(JobActions value, $Res Function(JobActions) _then) = _$JobActionsCopyWithImpl;
@useResult
$Res call({
 bool canStart, bool canPause, bool canResume, bool canSaveReport, bool canAddParts, bool canAddPhotos, bool canComplete, bool signatureRequired, Map<String, String> missingToComplete
});




}
/// @nodoc
class _$JobActionsCopyWithImpl<$Res>
    implements $JobActionsCopyWith<$Res> {
  _$JobActionsCopyWithImpl(this._self, this._then);

  final JobActions _self;
  final $Res Function(JobActions) _then;

/// Create a copy of JobActions
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? canStart = null,Object? canPause = null,Object? canResume = null,Object? canSaveReport = null,Object? canAddParts = null,Object? canAddPhotos = null,Object? canComplete = null,Object? signatureRequired = null,Object? missingToComplete = null,}) {
  return _then(_self.copyWith(
canStart: null == canStart ? _self.canStart : canStart // ignore: cast_nullable_to_non_nullable
as bool,canPause: null == canPause ? _self.canPause : canPause // ignore: cast_nullable_to_non_nullable
as bool,canResume: null == canResume ? _self.canResume : canResume // ignore: cast_nullable_to_non_nullable
as bool,canSaveReport: null == canSaveReport ? _self.canSaveReport : canSaveReport // ignore: cast_nullable_to_non_nullable
as bool,canAddParts: null == canAddParts ? _self.canAddParts : canAddParts // ignore: cast_nullable_to_non_nullable
as bool,canAddPhotos: null == canAddPhotos ? _self.canAddPhotos : canAddPhotos // ignore: cast_nullable_to_non_nullable
as bool,canComplete: null == canComplete ? _self.canComplete : canComplete // ignore: cast_nullable_to_non_nullable
as bool,signatureRequired: null == signatureRequired ? _self.signatureRequired : signatureRequired // ignore: cast_nullable_to_non_nullable
as bool,missingToComplete: null == missingToComplete ? _self.missingToComplete : missingToComplete // ignore: cast_nullable_to_non_nullable
as Map<String, String>,
  ));
}

}


/// Adds pattern-matching-related methods to [JobActions].
extension JobActionsPatterns on JobActions {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _JobActions value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _JobActions() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _JobActions value)  $default,){
final _that = this;
switch (_that) {
case _JobActions():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _JobActions value)?  $default,){
final _that = this;
switch (_that) {
case _JobActions() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool canStart,  bool canPause,  bool canResume,  bool canSaveReport,  bool canAddParts,  bool canAddPhotos,  bool canComplete,  bool signatureRequired,  Map<String, String> missingToComplete)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _JobActions() when $default != null:
return $default(_that.canStart,_that.canPause,_that.canResume,_that.canSaveReport,_that.canAddParts,_that.canAddPhotos,_that.canComplete,_that.signatureRequired,_that.missingToComplete);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool canStart,  bool canPause,  bool canResume,  bool canSaveReport,  bool canAddParts,  bool canAddPhotos,  bool canComplete,  bool signatureRequired,  Map<String, String> missingToComplete)  $default,) {final _that = this;
switch (_that) {
case _JobActions():
return $default(_that.canStart,_that.canPause,_that.canResume,_that.canSaveReport,_that.canAddParts,_that.canAddPhotos,_that.canComplete,_that.signatureRequired,_that.missingToComplete);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool canStart,  bool canPause,  bool canResume,  bool canSaveReport,  bool canAddParts,  bool canAddPhotos,  bool canComplete,  bool signatureRequired,  Map<String, String> missingToComplete)?  $default,) {final _that = this;
switch (_that) {
case _JobActions() when $default != null:
return $default(_that.canStart,_that.canPause,_that.canResume,_that.canSaveReport,_that.canAddParts,_that.canAddPhotos,_that.canComplete,_that.signatureRequired,_that.missingToComplete);case _:
  return null;

}
}

}

/// @nodoc


class _JobActions implements JobActions {
  const _JobActions({this.canStart = false, this.canPause = false, this.canResume = false, this.canSaveReport = false, this.canAddParts = false, this.canAddPhotos = false, this.canComplete = false, this.signatureRequired = false, final  Map<String, String> missingToComplete = const <String, String>{}}): _missingToComplete = missingToComplete;
  

@override@JsonKey() final  bool canStart;
@override@JsonKey() final  bool canPause;
@override@JsonKey() final  bool canResume;
@override@JsonKey() final  bool canSaveReport;
@override@JsonKey() final  bool canAddParts;
@override@JsonKey() final  bool canAddPhotos;
@override@JsonKey() final  bool canComplete;
@override@JsonKey() final  bool signatureRequired;
/// What the server still needs before Complete, `{field: message}`
/// (e.g. `sub_job_id: "Choose the sub job."`). Empty when ready.
 final  Map<String, String> _missingToComplete;
/// What the server still needs before Complete, `{field: message}`
/// (e.g. `sub_job_id: "Choose the sub job."`). Empty when ready.
@override@JsonKey() Map<String, String> get missingToComplete {
  if (_missingToComplete is EqualUnmodifiableMapView) return _missingToComplete;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_missingToComplete);
}


/// Create a copy of JobActions
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$JobActionsCopyWith<_JobActions> get copyWith => __$JobActionsCopyWithImpl<_JobActions>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _JobActions&&(identical(other.canStart, canStart) || other.canStart == canStart)&&(identical(other.canPause, canPause) || other.canPause == canPause)&&(identical(other.canResume, canResume) || other.canResume == canResume)&&(identical(other.canSaveReport, canSaveReport) || other.canSaveReport == canSaveReport)&&(identical(other.canAddParts, canAddParts) || other.canAddParts == canAddParts)&&(identical(other.canAddPhotos, canAddPhotos) || other.canAddPhotos == canAddPhotos)&&(identical(other.canComplete, canComplete) || other.canComplete == canComplete)&&(identical(other.signatureRequired, signatureRequired) || other.signatureRequired == signatureRequired)&&const DeepCollectionEquality().equals(other._missingToComplete, _missingToComplete));
}


@override
int get hashCode => Object.hash(runtimeType,canStart,canPause,canResume,canSaveReport,canAddParts,canAddPhotos,canComplete,signatureRequired,const DeepCollectionEquality().hash(_missingToComplete));

@override
String toString() {
  return 'JobActions(canStart: $canStart, canPause: $canPause, canResume: $canResume, canSaveReport: $canSaveReport, canAddParts: $canAddParts, canAddPhotos: $canAddPhotos, canComplete: $canComplete, signatureRequired: $signatureRequired, missingToComplete: $missingToComplete)';
}


}

/// @nodoc
abstract mixin class _$JobActionsCopyWith<$Res> implements $JobActionsCopyWith<$Res> {
  factory _$JobActionsCopyWith(_JobActions value, $Res Function(_JobActions) _then) = __$JobActionsCopyWithImpl;
@override @useResult
$Res call({
 bool canStart, bool canPause, bool canResume, bool canSaveReport, bool canAddParts, bool canAddPhotos, bool canComplete, bool signatureRequired, Map<String, String> missingToComplete
});




}
/// @nodoc
class __$JobActionsCopyWithImpl<$Res>
    implements _$JobActionsCopyWith<$Res> {
  __$JobActionsCopyWithImpl(this._self, this._then);

  final _JobActions _self;
  final $Res Function(_JobActions) _then;

/// Create a copy of JobActions
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? canStart = null,Object? canPause = null,Object? canResume = null,Object? canSaveReport = null,Object? canAddParts = null,Object? canAddPhotos = null,Object? canComplete = null,Object? signatureRequired = null,Object? missingToComplete = null,}) {
  return _then(_JobActions(
canStart: null == canStart ? _self.canStart : canStart // ignore: cast_nullable_to_non_nullable
as bool,canPause: null == canPause ? _self.canPause : canPause // ignore: cast_nullable_to_non_nullable
as bool,canResume: null == canResume ? _self.canResume : canResume // ignore: cast_nullable_to_non_nullable
as bool,canSaveReport: null == canSaveReport ? _self.canSaveReport : canSaveReport // ignore: cast_nullable_to_non_nullable
as bool,canAddParts: null == canAddParts ? _self.canAddParts : canAddParts // ignore: cast_nullable_to_non_nullable
as bool,canAddPhotos: null == canAddPhotos ? _self.canAddPhotos : canAddPhotos // ignore: cast_nullable_to_non_nullable
as bool,canComplete: null == canComplete ? _self.canComplete : canComplete // ignore: cast_nullable_to_non_nullable
as bool,signatureRequired: null == signatureRequired ? _self.signatureRequired : signatureRequired // ignore: cast_nullable_to_non_nullable
as bool,missingToComplete: null == missingToComplete ? _self._missingToComplete : missingToComplete // ignore: cast_nullable_to_non_nullable
as Map<String, String>,
  ));
}


}

/// @nodoc
mixin _$SubJobOption {

 String get id; String get name;
/// Create a copy of SubJobOption
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SubJobOptionCopyWith<SubJobOption> get copyWith => _$SubJobOptionCopyWithImpl<SubJobOption>(this as SubJobOption, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SubJobOption&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name));
}


@override
int get hashCode => Object.hash(runtimeType,id,name);

@override
String toString() {
  return 'SubJobOption(id: $id, name: $name)';
}


}

/// @nodoc
abstract mixin class $SubJobOptionCopyWith<$Res>  {
  factory $SubJobOptionCopyWith(SubJobOption value, $Res Function(SubJobOption) _then) = _$SubJobOptionCopyWithImpl;
@useResult
$Res call({
 String id, String name
});




}
/// @nodoc
class _$SubJobOptionCopyWithImpl<$Res>
    implements $SubJobOptionCopyWith<$Res> {
  _$SubJobOptionCopyWithImpl(this._self, this._then);

  final SubJobOption _self;
  final $Res Function(SubJobOption) _then;

/// Create a copy of SubJobOption
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [SubJobOption].
extension SubJobOptionPatterns on SubJobOption {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SubJobOption value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SubJobOption() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SubJobOption value)  $default,){
final _that = this;
switch (_that) {
case _SubJobOption():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SubJobOption value)?  $default,){
final _that = this;
switch (_that) {
case _SubJobOption() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SubJobOption() when $default != null:
return $default(_that.id,_that.name);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name)  $default,) {final _that = this;
switch (_that) {
case _SubJobOption():
return $default(_that.id,_that.name);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name)?  $default,) {final _that = this;
switch (_that) {
case _SubJobOption() when $default != null:
return $default(_that.id,_that.name);case _:
  return null;

}
}

}

/// @nodoc


class _SubJobOption implements SubJobOption {
  const _SubJobOption({required this.id, required this.name});
  

@override final  String id;
@override final  String name;

/// Create a copy of SubJobOption
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SubJobOptionCopyWith<_SubJobOption> get copyWith => __$SubJobOptionCopyWithImpl<_SubJobOption>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SubJobOption&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name));
}


@override
int get hashCode => Object.hash(runtimeType,id,name);

@override
String toString() {
  return 'SubJobOption(id: $id, name: $name)';
}


}

/// @nodoc
abstract mixin class _$SubJobOptionCopyWith<$Res> implements $SubJobOptionCopyWith<$Res> {
  factory _$SubJobOptionCopyWith(_SubJobOption value, $Res Function(_SubJobOption) _then) = __$SubJobOptionCopyWithImpl;
@override @useResult
$Res call({
 String id, String name
});




}
/// @nodoc
class __$SubJobOptionCopyWithImpl<$Res>
    implements _$SubJobOptionCopyWith<$Res> {
  __$SubJobOptionCopyWithImpl(this._self, this._then);

  final _SubJobOption _self;
  final $Res Function(_SubJobOption) _then;

/// Create a copy of SubJobOption
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,}) {
  return _then(_SubJobOption(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$BillingInfo {

 BillingBasis get basis;/// Ready to show, e.g. "Covered by AMC (AMC-2026-014, until 11 Nov 2027)".
 String? get label; bool get unitOnAmc; AmcContract? get contract;
/// Create a copy of BillingInfo
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BillingInfoCopyWith<BillingInfo> get copyWith => _$BillingInfoCopyWithImpl<BillingInfo>(this as BillingInfo, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BillingInfo&&(identical(other.basis, basis) || other.basis == basis)&&(identical(other.label, label) || other.label == label)&&(identical(other.unitOnAmc, unitOnAmc) || other.unitOnAmc == unitOnAmc)&&(identical(other.contract, contract) || other.contract == contract));
}


@override
int get hashCode => Object.hash(runtimeType,basis,label,unitOnAmc,contract);

@override
String toString() {
  return 'BillingInfo(basis: $basis, label: $label, unitOnAmc: $unitOnAmc, contract: $contract)';
}


}

/// @nodoc
abstract mixin class $BillingInfoCopyWith<$Res>  {
  factory $BillingInfoCopyWith(BillingInfo value, $Res Function(BillingInfo) _then) = _$BillingInfoCopyWithImpl;
@useResult
$Res call({
 BillingBasis basis, String? label, bool unitOnAmc, AmcContract? contract
});


$AmcContractCopyWith<$Res>? get contract;

}
/// @nodoc
class _$BillingInfoCopyWithImpl<$Res>
    implements $BillingInfoCopyWith<$Res> {
  _$BillingInfoCopyWithImpl(this._self, this._then);

  final BillingInfo _self;
  final $Res Function(BillingInfo) _then;

/// Create a copy of BillingInfo
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? basis = null,Object? label = freezed,Object? unitOnAmc = null,Object? contract = freezed,}) {
  return _then(_self.copyWith(
basis: null == basis ? _self.basis : basis // ignore: cast_nullable_to_non_nullable
as BillingBasis,label: freezed == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String?,unitOnAmc: null == unitOnAmc ? _self.unitOnAmc : unitOnAmc // ignore: cast_nullable_to_non_nullable
as bool,contract: freezed == contract ? _self.contract : contract // ignore: cast_nullable_to_non_nullable
as AmcContract?,
  ));
}
/// Create a copy of BillingInfo
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AmcContractCopyWith<$Res>? get contract {
    if (_self.contract == null) {
    return null;
  }

  return $AmcContractCopyWith<$Res>(_self.contract!, (value) {
    return _then(_self.copyWith(contract: value));
  });
}
}


/// Adds pattern-matching-related methods to [BillingInfo].
extension BillingInfoPatterns on BillingInfo {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BillingInfo value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BillingInfo() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BillingInfo value)  $default,){
final _that = this;
switch (_that) {
case _BillingInfo():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BillingInfo value)?  $default,){
final _that = this;
switch (_that) {
case _BillingInfo() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( BillingBasis basis,  String? label,  bool unitOnAmc,  AmcContract? contract)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BillingInfo() when $default != null:
return $default(_that.basis,_that.label,_that.unitOnAmc,_that.contract);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( BillingBasis basis,  String? label,  bool unitOnAmc,  AmcContract? contract)  $default,) {final _that = this;
switch (_that) {
case _BillingInfo():
return $default(_that.basis,_that.label,_that.unitOnAmc,_that.contract);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( BillingBasis basis,  String? label,  bool unitOnAmc,  AmcContract? contract)?  $default,) {final _that = this;
switch (_that) {
case _BillingInfo() when $default != null:
return $default(_that.basis,_that.label,_that.unitOnAmc,_that.contract);case _:
  return null;

}
}

}

/// @nodoc


class _BillingInfo implements BillingInfo {
  const _BillingInfo({this.basis = BillingBasis.unknown, this.label, this.unitOnAmc = false, this.contract});
  

@override@JsonKey() final  BillingBasis basis;
/// Ready to show, e.g. "Covered by AMC (AMC-2026-014, until 11 Nov 2027)".
@override final  String? label;
@override@JsonKey() final  bool unitOnAmc;
@override final  AmcContract? contract;

/// Create a copy of BillingInfo
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BillingInfoCopyWith<_BillingInfo> get copyWith => __$BillingInfoCopyWithImpl<_BillingInfo>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _BillingInfo&&(identical(other.basis, basis) || other.basis == basis)&&(identical(other.label, label) || other.label == label)&&(identical(other.unitOnAmc, unitOnAmc) || other.unitOnAmc == unitOnAmc)&&(identical(other.contract, contract) || other.contract == contract));
}


@override
int get hashCode => Object.hash(runtimeType,basis,label,unitOnAmc,contract);

@override
String toString() {
  return 'BillingInfo(basis: $basis, label: $label, unitOnAmc: $unitOnAmc, contract: $contract)';
}


}

/// @nodoc
abstract mixin class _$BillingInfoCopyWith<$Res> implements $BillingInfoCopyWith<$Res> {
  factory _$BillingInfoCopyWith(_BillingInfo value, $Res Function(_BillingInfo) _then) = __$BillingInfoCopyWithImpl;
@override @useResult
$Res call({
 BillingBasis basis, String? label, bool unitOnAmc, AmcContract? contract
});


@override $AmcContractCopyWith<$Res>? get contract;

}
/// @nodoc
class __$BillingInfoCopyWithImpl<$Res>
    implements _$BillingInfoCopyWith<$Res> {
  __$BillingInfoCopyWithImpl(this._self, this._then);

  final _BillingInfo _self;
  final $Res Function(_BillingInfo) _then;

/// Create a copy of BillingInfo
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? basis = null,Object? label = freezed,Object? unitOnAmc = null,Object? contract = freezed,}) {
  return _then(_BillingInfo(
basis: null == basis ? _self.basis : basis // ignore: cast_nullable_to_non_nullable
as BillingBasis,label: freezed == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String?,unitOnAmc: null == unitOnAmc ? _self.unitOnAmc : unitOnAmc // ignore: cast_nullable_to_non_nullable
as bool,contract: freezed == contract ? _self.contract : contract // ignore: cast_nullable_to_non_nullable
as AmcContract?,
  ));
}

/// Create a copy of BillingInfo
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AmcContractCopyWith<$Res>? get contract {
    if (_self.contract == null) {
    return null;
  }

  return $AmcContractCopyWith<$Res>(_self.contract!, (value) {
    return _then(_self.copyWith(contract: value));
  });
}
}

/// @nodoc
mixin _$AmcContract {

 String? get number; String? get name; DateTime? get startDate; DateTime? get endDate; bool get current;/// What the contract covers. TODO(verify): item shape; parsed as text lines.
 List<String> get coverage;
/// Create a copy of AmcContract
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AmcContractCopyWith<AmcContract> get copyWith => _$AmcContractCopyWithImpl<AmcContract>(this as AmcContract, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AmcContract&&(identical(other.number, number) || other.number == number)&&(identical(other.name, name) || other.name == name)&&(identical(other.startDate, startDate) || other.startDate == startDate)&&(identical(other.endDate, endDate) || other.endDate == endDate)&&(identical(other.current, current) || other.current == current)&&const DeepCollectionEquality().equals(other.coverage, coverage));
}


@override
int get hashCode => Object.hash(runtimeType,number,name,startDate,endDate,current,const DeepCollectionEquality().hash(coverage));

@override
String toString() {
  return 'AmcContract(number: $number, name: $name, startDate: $startDate, endDate: $endDate, current: $current, coverage: $coverage)';
}


}

/// @nodoc
abstract mixin class $AmcContractCopyWith<$Res>  {
  factory $AmcContractCopyWith(AmcContract value, $Res Function(AmcContract) _then) = _$AmcContractCopyWithImpl;
@useResult
$Res call({
 String? number, String? name, DateTime? startDate, DateTime? endDate, bool current, List<String> coverage
});




}
/// @nodoc
class _$AmcContractCopyWithImpl<$Res>
    implements $AmcContractCopyWith<$Res> {
  _$AmcContractCopyWithImpl(this._self, this._then);

  final AmcContract _self;
  final $Res Function(AmcContract) _then;

/// Create a copy of AmcContract
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? number = freezed,Object? name = freezed,Object? startDate = freezed,Object? endDate = freezed,Object? current = null,Object? coverage = null,}) {
  return _then(_self.copyWith(
number: freezed == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as String?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,startDate: freezed == startDate ? _self.startDate : startDate // ignore: cast_nullable_to_non_nullable
as DateTime?,endDate: freezed == endDate ? _self.endDate : endDate // ignore: cast_nullable_to_non_nullable
as DateTime?,current: null == current ? _self.current : current // ignore: cast_nullable_to_non_nullable
as bool,coverage: null == coverage ? _self.coverage : coverage // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [AmcContract].
extension AmcContractPatterns on AmcContract {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AmcContract value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AmcContract() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AmcContract value)  $default,){
final _that = this;
switch (_that) {
case _AmcContract():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AmcContract value)?  $default,){
final _that = this;
switch (_that) {
case _AmcContract() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? number,  String? name,  DateTime? startDate,  DateTime? endDate,  bool current,  List<String> coverage)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AmcContract() when $default != null:
return $default(_that.number,_that.name,_that.startDate,_that.endDate,_that.current,_that.coverage);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? number,  String? name,  DateTime? startDate,  DateTime? endDate,  bool current,  List<String> coverage)  $default,) {final _that = this;
switch (_that) {
case _AmcContract():
return $default(_that.number,_that.name,_that.startDate,_that.endDate,_that.current,_that.coverage);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? number,  String? name,  DateTime? startDate,  DateTime? endDate,  bool current,  List<String> coverage)?  $default,) {final _that = this;
switch (_that) {
case _AmcContract() when $default != null:
return $default(_that.number,_that.name,_that.startDate,_that.endDate,_that.current,_that.coverage);case _:
  return null;

}
}

}

/// @nodoc


class _AmcContract implements AmcContract {
  const _AmcContract({this.number, this.name, this.startDate, this.endDate, this.current = false, final  List<String> coverage = const []}): _coverage = coverage;
  

@override final  String? number;
@override final  String? name;
@override final  DateTime? startDate;
@override final  DateTime? endDate;
@override@JsonKey() final  bool current;
/// What the contract covers. TODO(verify): item shape; parsed as text lines.
 final  List<String> _coverage;
/// What the contract covers. TODO(verify): item shape; parsed as text lines.
@override@JsonKey() List<String> get coverage {
  if (_coverage is EqualUnmodifiableListView) return _coverage;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_coverage);
}


/// Create a copy of AmcContract
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AmcContractCopyWith<_AmcContract> get copyWith => __$AmcContractCopyWithImpl<_AmcContract>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AmcContract&&(identical(other.number, number) || other.number == number)&&(identical(other.name, name) || other.name == name)&&(identical(other.startDate, startDate) || other.startDate == startDate)&&(identical(other.endDate, endDate) || other.endDate == endDate)&&(identical(other.current, current) || other.current == current)&&const DeepCollectionEquality().equals(other._coverage, _coverage));
}


@override
int get hashCode => Object.hash(runtimeType,number,name,startDate,endDate,current,const DeepCollectionEquality().hash(_coverage));

@override
String toString() {
  return 'AmcContract(number: $number, name: $name, startDate: $startDate, endDate: $endDate, current: $current, coverage: $coverage)';
}


}

/// @nodoc
abstract mixin class _$AmcContractCopyWith<$Res> implements $AmcContractCopyWith<$Res> {
  factory _$AmcContractCopyWith(_AmcContract value, $Res Function(_AmcContract) _then) = __$AmcContractCopyWithImpl;
@override @useResult
$Res call({
 String? number, String? name, DateTime? startDate, DateTime? endDate, bool current, List<String> coverage
});




}
/// @nodoc
class __$AmcContractCopyWithImpl<$Res>
    implements _$AmcContractCopyWith<$Res> {
  __$AmcContractCopyWithImpl(this._self, this._then);

  final _AmcContract _self;
  final $Res Function(_AmcContract) _then;

/// Create a copy of AmcContract
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? number = freezed,Object? name = freezed,Object? startDate = freezed,Object? endDate = freezed,Object? current = null,Object? coverage = null,}) {
  return _then(_AmcContract(
number: freezed == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as String?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,startDate: freezed == startDate ? _self.startDate : startDate // ignore: cast_nullable_to_non_nullable
as DateTime?,endDate: freezed == endDate ? _self.endDate : endDate // ignore: cast_nullable_to_non_nullable
as DateTime?,current: null == current ? _self.current : current // ignore: cast_nullable_to_non_nullable
as bool,coverage: null == coverage ? _self._coverage : coverage // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}

// dart format on
