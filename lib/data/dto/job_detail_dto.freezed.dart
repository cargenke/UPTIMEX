// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'job_detail_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$JobDetailDto {

/// The list-item fields (id, job_number, status, customer, site, ...).
@JsonKey(readValue: _self, fromJson: _jobFromJson, includeToJson: false) JobDto get job;@JsonKey(fromJson: asString) String? get problemDescription;@JsonKey(fromJson: asDateTime) DateTime? get requestedDate;@JsonKey(fromJson: asInt) int? get expectedDurationMinutes;@JsonKey(fromJson: asDateTime) DateTime? get dispatchedAt;@JsonKey(fromJson: asDateTime) DateTime? get arrivedAt;@JsonKey(fromJson: asDateTime) DateTime? get startedAt;@JsonKey(fromJson: asDateTime) DateTime? get pausedAt;@JsonKey(fromJson: asString) String? get pauseReason;@JsonKey(fromJson: asDateTime) DateTime? get completedAt;@JsonKey(fromJson: _jobTypeFromJson, includeToJson: false) JobTypeDto? get jobType;@JsonKey(fromJson: _customerFromJson, includeToJson: false) CustomerDetailsDto? get customerDetails;@JsonKey(fromJson: _siteFromJson, includeToJson: false) SiteDetailsDto? get siteDetails;@JsonKey(fromJson: _equipmentFromJson, includeToJson: false) EquipmentDetailsDto? get equipmentDetails;@JsonKey(fromJson: _reportFromJson, includeToJson: false) ReportDto? get report;// TODO(verify): item shape (was empty in the sample).
@JsonKey(fromJson: _rawList) List<Map<String, dynamic>> get parts;@JsonKey(fromJson: asDouble) double? get partsTotal;@JsonKey(fromJson: asString) String? get partsProductLine;// TODO(verify): item shape (was empty in the sample).
@JsonKey(fromJson: _rawList) List<Map<String, dynamic>> get photos;/// Customer signature: null or `{signed_at, url}`.
@JsonKey(includeToJson: false) Object? get signature;/// Technician signature: null or `{signed_at, url}`.
@JsonKey(includeToJson: false) Object? get technicianSignature;/// `{basis, label, unit_on_amc, contract}`; parsed by [parseBilling].
@JsonKey(includeToJson: false) Object? get billing;// TODO(verify): job conversation exists; message shape unknown (was empty).
@JsonKey(fromJson: _rawList) List<Map<String, dynamic>> get conversation;@JsonKey(fromJson: _timelineFromJson, includeToJson: false) List<TimelineEntryDto> get timeline;@JsonKey(fromJson: _actionsFromJson, includeToJson: false) JobActionsDto get actions;
/// Create a copy of JobDetailDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$JobDetailDtoCopyWith<JobDetailDto> get copyWith => _$JobDetailDtoCopyWithImpl<JobDetailDto>(this as JobDetailDto, _$identity);

  /// Serializes this JobDetailDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is JobDetailDto&&(identical(other.job, job) || other.job == job)&&(identical(other.problemDescription, problemDescription) || other.problemDescription == problemDescription)&&(identical(other.requestedDate, requestedDate) || other.requestedDate == requestedDate)&&(identical(other.expectedDurationMinutes, expectedDurationMinutes) || other.expectedDurationMinutes == expectedDurationMinutes)&&(identical(other.dispatchedAt, dispatchedAt) || other.dispatchedAt == dispatchedAt)&&(identical(other.arrivedAt, arrivedAt) || other.arrivedAt == arrivedAt)&&(identical(other.startedAt, startedAt) || other.startedAt == startedAt)&&(identical(other.pausedAt, pausedAt) || other.pausedAt == pausedAt)&&(identical(other.pauseReason, pauseReason) || other.pauseReason == pauseReason)&&(identical(other.completedAt, completedAt) || other.completedAt == completedAt)&&(identical(other.jobType, jobType) || other.jobType == jobType)&&(identical(other.customerDetails, customerDetails) || other.customerDetails == customerDetails)&&(identical(other.siteDetails, siteDetails) || other.siteDetails == siteDetails)&&(identical(other.equipmentDetails, equipmentDetails) || other.equipmentDetails == equipmentDetails)&&(identical(other.report, report) || other.report == report)&&const DeepCollectionEquality().equals(other.parts, parts)&&(identical(other.partsTotal, partsTotal) || other.partsTotal == partsTotal)&&(identical(other.partsProductLine, partsProductLine) || other.partsProductLine == partsProductLine)&&const DeepCollectionEquality().equals(other.photos, photos)&&const DeepCollectionEquality().equals(other.signature, signature)&&const DeepCollectionEquality().equals(other.technicianSignature, technicianSignature)&&const DeepCollectionEquality().equals(other.billing, billing)&&const DeepCollectionEquality().equals(other.conversation, conversation)&&const DeepCollectionEquality().equals(other.timeline, timeline)&&(identical(other.actions, actions) || other.actions == actions));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,job,problemDescription,requestedDate,expectedDurationMinutes,dispatchedAt,arrivedAt,startedAt,pausedAt,pauseReason,completedAt,jobType,customerDetails,siteDetails,equipmentDetails,report,const DeepCollectionEquality().hash(parts),partsTotal,partsProductLine,const DeepCollectionEquality().hash(photos),const DeepCollectionEquality().hash(signature),const DeepCollectionEquality().hash(technicianSignature),const DeepCollectionEquality().hash(billing),const DeepCollectionEquality().hash(conversation),const DeepCollectionEquality().hash(timeline),actions]);

@override
String toString() {
  return 'JobDetailDto(job: $job, problemDescription: $problemDescription, requestedDate: $requestedDate, expectedDurationMinutes: $expectedDurationMinutes, dispatchedAt: $dispatchedAt, arrivedAt: $arrivedAt, startedAt: $startedAt, pausedAt: $pausedAt, pauseReason: $pauseReason, completedAt: $completedAt, jobType: $jobType, customerDetails: $customerDetails, siteDetails: $siteDetails, equipmentDetails: $equipmentDetails, report: $report, parts: $parts, partsTotal: $partsTotal, partsProductLine: $partsProductLine, photos: $photos, signature: $signature, technicianSignature: $technicianSignature, billing: $billing, conversation: $conversation, timeline: $timeline, actions: $actions)';
}


}

/// @nodoc
abstract mixin class $JobDetailDtoCopyWith<$Res>  {
  factory $JobDetailDtoCopyWith(JobDetailDto value, $Res Function(JobDetailDto) _then) = _$JobDetailDtoCopyWithImpl;
@useResult
$Res call({
@JsonKey(readValue: _self, fromJson: _jobFromJson, includeToJson: false) JobDto job,@JsonKey(fromJson: asString) String? problemDescription,@JsonKey(fromJson: asDateTime) DateTime? requestedDate,@JsonKey(fromJson: asInt) int? expectedDurationMinutes,@JsonKey(fromJson: asDateTime) DateTime? dispatchedAt,@JsonKey(fromJson: asDateTime) DateTime? arrivedAt,@JsonKey(fromJson: asDateTime) DateTime? startedAt,@JsonKey(fromJson: asDateTime) DateTime? pausedAt,@JsonKey(fromJson: asString) String? pauseReason,@JsonKey(fromJson: asDateTime) DateTime? completedAt,@JsonKey(fromJson: _jobTypeFromJson, includeToJson: false) JobTypeDto? jobType,@JsonKey(fromJson: _customerFromJson, includeToJson: false) CustomerDetailsDto? customerDetails,@JsonKey(fromJson: _siteFromJson, includeToJson: false) SiteDetailsDto? siteDetails,@JsonKey(fromJson: _equipmentFromJson, includeToJson: false) EquipmentDetailsDto? equipmentDetails,@JsonKey(fromJson: _reportFromJson, includeToJson: false) ReportDto? report,@JsonKey(fromJson: _rawList) List<Map<String, dynamic>> parts,@JsonKey(fromJson: asDouble) double? partsTotal,@JsonKey(fromJson: asString) String? partsProductLine,@JsonKey(fromJson: _rawList) List<Map<String, dynamic>> photos,@JsonKey(includeToJson: false) Object? signature,@JsonKey(includeToJson: false) Object? technicianSignature,@JsonKey(includeToJson: false) Object? billing,@JsonKey(fromJson: _rawList) List<Map<String, dynamic>> conversation,@JsonKey(fromJson: _timelineFromJson, includeToJson: false) List<TimelineEntryDto> timeline,@JsonKey(fromJson: _actionsFromJson, includeToJson: false) JobActionsDto actions
});


$JobDtoCopyWith<$Res> get job;$JobTypeDtoCopyWith<$Res>? get jobType;$CustomerDetailsDtoCopyWith<$Res>? get customerDetails;$SiteDetailsDtoCopyWith<$Res>? get siteDetails;$EquipmentDetailsDtoCopyWith<$Res>? get equipmentDetails;$ReportDtoCopyWith<$Res>? get report;$JobActionsDtoCopyWith<$Res> get actions;

}
/// @nodoc
class _$JobDetailDtoCopyWithImpl<$Res>
    implements $JobDetailDtoCopyWith<$Res> {
  _$JobDetailDtoCopyWithImpl(this._self, this._then);

  final JobDetailDto _self;
  final $Res Function(JobDetailDto) _then;

/// Create a copy of JobDetailDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? job = null,Object? problemDescription = freezed,Object? requestedDate = freezed,Object? expectedDurationMinutes = freezed,Object? dispatchedAt = freezed,Object? arrivedAt = freezed,Object? startedAt = freezed,Object? pausedAt = freezed,Object? pauseReason = freezed,Object? completedAt = freezed,Object? jobType = freezed,Object? customerDetails = freezed,Object? siteDetails = freezed,Object? equipmentDetails = freezed,Object? report = freezed,Object? parts = null,Object? partsTotal = freezed,Object? partsProductLine = freezed,Object? photos = null,Object? signature = freezed,Object? technicianSignature = freezed,Object? billing = freezed,Object? conversation = null,Object? timeline = null,Object? actions = null,}) {
  return _then(_self.copyWith(
job: null == job ? _self.job : job // ignore: cast_nullable_to_non_nullable
as JobDto,problemDescription: freezed == problemDescription ? _self.problemDescription : problemDescription // ignore: cast_nullable_to_non_nullable
as String?,requestedDate: freezed == requestedDate ? _self.requestedDate : requestedDate // ignore: cast_nullable_to_non_nullable
as DateTime?,expectedDurationMinutes: freezed == expectedDurationMinutes ? _self.expectedDurationMinutes : expectedDurationMinutes // ignore: cast_nullable_to_non_nullable
as int?,dispatchedAt: freezed == dispatchedAt ? _self.dispatchedAt : dispatchedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,arrivedAt: freezed == arrivedAt ? _self.arrivedAt : arrivedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,startedAt: freezed == startedAt ? _self.startedAt : startedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,pausedAt: freezed == pausedAt ? _self.pausedAt : pausedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,pauseReason: freezed == pauseReason ? _self.pauseReason : pauseReason // ignore: cast_nullable_to_non_nullable
as String?,completedAt: freezed == completedAt ? _self.completedAt : completedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,jobType: freezed == jobType ? _self.jobType : jobType // ignore: cast_nullable_to_non_nullable
as JobTypeDto?,customerDetails: freezed == customerDetails ? _self.customerDetails : customerDetails // ignore: cast_nullable_to_non_nullable
as CustomerDetailsDto?,siteDetails: freezed == siteDetails ? _self.siteDetails : siteDetails // ignore: cast_nullable_to_non_nullable
as SiteDetailsDto?,equipmentDetails: freezed == equipmentDetails ? _self.equipmentDetails : equipmentDetails // ignore: cast_nullable_to_non_nullable
as EquipmentDetailsDto?,report: freezed == report ? _self.report : report // ignore: cast_nullable_to_non_nullable
as ReportDto?,parts: null == parts ? _self.parts : parts // ignore: cast_nullable_to_non_nullable
as List<Map<String, dynamic>>,partsTotal: freezed == partsTotal ? _self.partsTotal : partsTotal // ignore: cast_nullable_to_non_nullable
as double?,partsProductLine: freezed == partsProductLine ? _self.partsProductLine : partsProductLine // ignore: cast_nullable_to_non_nullable
as String?,photos: null == photos ? _self.photos : photos // ignore: cast_nullable_to_non_nullable
as List<Map<String, dynamic>>,signature: freezed == signature ? _self.signature : signature ,technicianSignature: freezed == technicianSignature ? _self.technicianSignature : technicianSignature ,billing: freezed == billing ? _self.billing : billing ,conversation: null == conversation ? _self.conversation : conversation // ignore: cast_nullable_to_non_nullable
as List<Map<String, dynamic>>,timeline: null == timeline ? _self.timeline : timeline // ignore: cast_nullable_to_non_nullable
as List<TimelineEntryDto>,actions: null == actions ? _self.actions : actions // ignore: cast_nullable_to_non_nullable
as JobActionsDto,
  ));
}
/// Create a copy of JobDetailDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$JobDtoCopyWith<$Res> get job {
  
  return $JobDtoCopyWith<$Res>(_self.job, (value) {
    return _then(_self.copyWith(job: value));
  });
}/// Create a copy of JobDetailDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$JobTypeDtoCopyWith<$Res>? get jobType {
    if (_self.jobType == null) {
    return null;
  }

  return $JobTypeDtoCopyWith<$Res>(_self.jobType!, (value) {
    return _then(_self.copyWith(jobType: value));
  });
}/// Create a copy of JobDetailDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CustomerDetailsDtoCopyWith<$Res>? get customerDetails {
    if (_self.customerDetails == null) {
    return null;
  }

  return $CustomerDetailsDtoCopyWith<$Res>(_self.customerDetails!, (value) {
    return _then(_self.copyWith(customerDetails: value));
  });
}/// Create a copy of JobDetailDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SiteDetailsDtoCopyWith<$Res>? get siteDetails {
    if (_self.siteDetails == null) {
    return null;
  }

  return $SiteDetailsDtoCopyWith<$Res>(_self.siteDetails!, (value) {
    return _then(_self.copyWith(siteDetails: value));
  });
}/// Create a copy of JobDetailDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$EquipmentDetailsDtoCopyWith<$Res>? get equipmentDetails {
    if (_self.equipmentDetails == null) {
    return null;
  }

  return $EquipmentDetailsDtoCopyWith<$Res>(_self.equipmentDetails!, (value) {
    return _then(_self.copyWith(equipmentDetails: value));
  });
}/// Create a copy of JobDetailDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ReportDtoCopyWith<$Res>? get report {
    if (_self.report == null) {
    return null;
  }

  return $ReportDtoCopyWith<$Res>(_self.report!, (value) {
    return _then(_self.copyWith(report: value));
  });
}/// Create a copy of JobDetailDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$JobActionsDtoCopyWith<$Res> get actions {
  
  return $JobActionsDtoCopyWith<$Res>(_self.actions, (value) {
    return _then(_self.copyWith(actions: value));
  });
}
}


/// Adds pattern-matching-related methods to [JobDetailDto].
extension JobDetailDtoPatterns on JobDetailDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _JobDetailDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _JobDetailDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _JobDetailDto value)  $default,){
final _that = this;
switch (_that) {
case _JobDetailDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _JobDetailDto value)?  $default,){
final _that = this;
switch (_that) {
case _JobDetailDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(readValue: _self, fromJson: _jobFromJson, includeToJson: false)  JobDto job, @JsonKey(fromJson: asString)  String? problemDescription, @JsonKey(fromJson: asDateTime)  DateTime? requestedDate, @JsonKey(fromJson: asInt)  int? expectedDurationMinutes, @JsonKey(fromJson: asDateTime)  DateTime? dispatchedAt, @JsonKey(fromJson: asDateTime)  DateTime? arrivedAt, @JsonKey(fromJson: asDateTime)  DateTime? startedAt, @JsonKey(fromJson: asDateTime)  DateTime? pausedAt, @JsonKey(fromJson: asString)  String? pauseReason, @JsonKey(fromJson: asDateTime)  DateTime? completedAt, @JsonKey(fromJson: _jobTypeFromJson, includeToJson: false)  JobTypeDto? jobType, @JsonKey(fromJson: _customerFromJson, includeToJson: false)  CustomerDetailsDto? customerDetails, @JsonKey(fromJson: _siteFromJson, includeToJson: false)  SiteDetailsDto? siteDetails, @JsonKey(fromJson: _equipmentFromJson, includeToJson: false)  EquipmentDetailsDto? equipmentDetails, @JsonKey(fromJson: _reportFromJson, includeToJson: false)  ReportDto? report, @JsonKey(fromJson: _rawList)  List<Map<String, dynamic>> parts, @JsonKey(fromJson: asDouble)  double? partsTotal, @JsonKey(fromJson: asString)  String? partsProductLine, @JsonKey(fromJson: _rawList)  List<Map<String, dynamic>> photos, @JsonKey(includeToJson: false)  Object? signature, @JsonKey(includeToJson: false)  Object? technicianSignature, @JsonKey(includeToJson: false)  Object? billing, @JsonKey(fromJson: _rawList)  List<Map<String, dynamic>> conversation, @JsonKey(fromJson: _timelineFromJson, includeToJson: false)  List<TimelineEntryDto> timeline, @JsonKey(fromJson: _actionsFromJson, includeToJson: false)  JobActionsDto actions)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _JobDetailDto() when $default != null:
return $default(_that.job,_that.problemDescription,_that.requestedDate,_that.expectedDurationMinutes,_that.dispatchedAt,_that.arrivedAt,_that.startedAt,_that.pausedAt,_that.pauseReason,_that.completedAt,_that.jobType,_that.customerDetails,_that.siteDetails,_that.equipmentDetails,_that.report,_that.parts,_that.partsTotal,_that.partsProductLine,_that.photos,_that.signature,_that.technicianSignature,_that.billing,_that.conversation,_that.timeline,_that.actions);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(readValue: _self, fromJson: _jobFromJson, includeToJson: false)  JobDto job, @JsonKey(fromJson: asString)  String? problemDescription, @JsonKey(fromJson: asDateTime)  DateTime? requestedDate, @JsonKey(fromJson: asInt)  int? expectedDurationMinutes, @JsonKey(fromJson: asDateTime)  DateTime? dispatchedAt, @JsonKey(fromJson: asDateTime)  DateTime? arrivedAt, @JsonKey(fromJson: asDateTime)  DateTime? startedAt, @JsonKey(fromJson: asDateTime)  DateTime? pausedAt, @JsonKey(fromJson: asString)  String? pauseReason, @JsonKey(fromJson: asDateTime)  DateTime? completedAt, @JsonKey(fromJson: _jobTypeFromJson, includeToJson: false)  JobTypeDto? jobType, @JsonKey(fromJson: _customerFromJson, includeToJson: false)  CustomerDetailsDto? customerDetails, @JsonKey(fromJson: _siteFromJson, includeToJson: false)  SiteDetailsDto? siteDetails, @JsonKey(fromJson: _equipmentFromJson, includeToJson: false)  EquipmentDetailsDto? equipmentDetails, @JsonKey(fromJson: _reportFromJson, includeToJson: false)  ReportDto? report, @JsonKey(fromJson: _rawList)  List<Map<String, dynamic>> parts, @JsonKey(fromJson: asDouble)  double? partsTotal, @JsonKey(fromJson: asString)  String? partsProductLine, @JsonKey(fromJson: _rawList)  List<Map<String, dynamic>> photos, @JsonKey(includeToJson: false)  Object? signature, @JsonKey(includeToJson: false)  Object? technicianSignature, @JsonKey(includeToJson: false)  Object? billing, @JsonKey(fromJson: _rawList)  List<Map<String, dynamic>> conversation, @JsonKey(fromJson: _timelineFromJson, includeToJson: false)  List<TimelineEntryDto> timeline, @JsonKey(fromJson: _actionsFromJson, includeToJson: false)  JobActionsDto actions)  $default,) {final _that = this;
switch (_that) {
case _JobDetailDto():
return $default(_that.job,_that.problemDescription,_that.requestedDate,_that.expectedDurationMinutes,_that.dispatchedAt,_that.arrivedAt,_that.startedAt,_that.pausedAt,_that.pauseReason,_that.completedAt,_that.jobType,_that.customerDetails,_that.siteDetails,_that.equipmentDetails,_that.report,_that.parts,_that.partsTotal,_that.partsProductLine,_that.photos,_that.signature,_that.technicianSignature,_that.billing,_that.conversation,_that.timeline,_that.actions);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(readValue: _self, fromJson: _jobFromJson, includeToJson: false)  JobDto job, @JsonKey(fromJson: asString)  String? problemDescription, @JsonKey(fromJson: asDateTime)  DateTime? requestedDate, @JsonKey(fromJson: asInt)  int? expectedDurationMinutes, @JsonKey(fromJson: asDateTime)  DateTime? dispatchedAt, @JsonKey(fromJson: asDateTime)  DateTime? arrivedAt, @JsonKey(fromJson: asDateTime)  DateTime? startedAt, @JsonKey(fromJson: asDateTime)  DateTime? pausedAt, @JsonKey(fromJson: asString)  String? pauseReason, @JsonKey(fromJson: asDateTime)  DateTime? completedAt, @JsonKey(fromJson: _jobTypeFromJson, includeToJson: false)  JobTypeDto? jobType, @JsonKey(fromJson: _customerFromJson, includeToJson: false)  CustomerDetailsDto? customerDetails, @JsonKey(fromJson: _siteFromJson, includeToJson: false)  SiteDetailsDto? siteDetails, @JsonKey(fromJson: _equipmentFromJson, includeToJson: false)  EquipmentDetailsDto? equipmentDetails, @JsonKey(fromJson: _reportFromJson, includeToJson: false)  ReportDto? report, @JsonKey(fromJson: _rawList)  List<Map<String, dynamic>> parts, @JsonKey(fromJson: asDouble)  double? partsTotal, @JsonKey(fromJson: asString)  String? partsProductLine, @JsonKey(fromJson: _rawList)  List<Map<String, dynamic>> photos, @JsonKey(includeToJson: false)  Object? signature, @JsonKey(includeToJson: false)  Object? technicianSignature, @JsonKey(includeToJson: false)  Object? billing, @JsonKey(fromJson: _rawList)  List<Map<String, dynamic>> conversation, @JsonKey(fromJson: _timelineFromJson, includeToJson: false)  List<TimelineEntryDto> timeline, @JsonKey(fromJson: _actionsFromJson, includeToJson: false)  JobActionsDto actions)?  $default,) {final _that = this;
switch (_that) {
case _JobDetailDto() when $default != null:
return $default(_that.job,_that.problemDescription,_that.requestedDate,_that.expectedDurationMinutes,_that.dispatchedAt,_that.arrivedAt,_that.startedAt,_that.pausedAt,_that.pauseReason,_that.completedAt,_that.jobType,_that.customerDetails,_that.siteDetails,_that.equipmentDetails,_that.report,_that.parts,_that.partsTotal,_that.partsProductLine,_that.photos,_that.signature,_that.technicianSignature,_that.billing,_that.conversation,_that.timeline,_that.actions);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _JobDetailDto extends JobDetailDto {
  const _JobDetailDto({@JsonKey(readValue: _self, fromJson: _jobFromJson, includeToJson: false) required this.job, @JsonKey(fromJson: asString) this.problemDescription, @JsonKey(fromJson: asDateTime) this.requestedDate, @JsonKey(fromJson: asInt) this.expectedDurationMinutes, @JsonKey(fromJson: asDateTime) this.dispatchedAt, @JsonKey(fromJson: asDateTime) this.arrivedAt, @JsonKey(fromJson: asDateTime) this.startedAt, @JsonKey(fromJson: asDateTime) this.pausedAt, @JsonKey(fromJson: asString) this.pauseReason, @JsonKey(fromJson: asDateTime) this.completedAt, @JsonKey(fromJson: _jobTypeFromJson, includeToJson: false) this.jobType, @JsonKey(fromJson: _customerFromJson, includeToJson: false) this.customerDetails, @JsonKey(fromJson: _siteFromJson, includeToJson: false) this.siteDetails, @JsonKey(fromJson: _equipmentFromJson, includeToJson: false) this.equipmentDetails, @JsonKey(fromJson: _reportFromJson, includeToJson: false) this.report, @JsonKey(fromJson: _rawList) final  List<Map<String, dynamic>> parts = const [], @JsonKey(fromJson: asDouble) this.partsTotal, @JsonKey(fromJson: asString) this.partsProductLine, @JsonKey(fromJson: _rawList) final  List<Map<String, dynamic>> photos = const [], @JsonKey(includeToJson: false) this.signature, @JsonKey(includeToJson: false) this.technicianSignature, @JsonKey(includeToJson: false) this.billing, @JsonKey(fromJson: _rawList) final  List<Map<String, dynamic>> conversation = const [], @JsonKey(fromJson: _timelineFromJson, includeToJson: false) final  List<TimelineEntryDto> timeline = const [], @JsonKey(fromJson: _actionsFromJson, includeToJson: false) this.actions = const JobActionsDto()}): _parts = parts,_photos = photos,_conversation = conversation,_timeline = timeline,super._();
  factory _JobDetailDto.fromJson(Map<String, dynamic> json) => _$JobDetailDtoFromJson(json);

/// The list-item fields (id, job_number, status, customer, site, ...).
@override@JsonKey(readValue: _self, fromJson: _jobFromJson, includeToJson: false) final  JobDto job;
@override@JsonKey(fromJson: asString) final  String? problemDescription;
@override@JsonKey(fromJson: asDateTime) final  DateTime? requestedDate;
@override@JsonKey(fromJson: asInt) final  int? expectedDurationMinutes;
@override@JsonKey(fromJson: asDateTime) final  DateTime? dispatchedAt;
@override@JsonKey(fromJson: asDateTime) final  DateTime? arrivedAt;
@override@JsonKey(fromJson: asDateTime) final  DateTime? startedAt;
@override@JsonKey(fromJson: asDateTime) final  DateTime? pausedAt;
@override@JsonKey(fromJson: asString) final  String? pauseReason;
@override@JsonKey(fromJson: asDateTime) final  DateTime? completedAt;
@override@JsonKey(fromJson: _jobTypeFromJson, includeToJson: false) final  JobTypeDto? jobType;
@override@JsonKey(fromJson: _customerFromJson, includeToJson: false) final  CustomerDetailsDto? customerDetails;
@override@JsonKey(fromJson: _siteFromJson, includeToJson: false) final  SiteDetailsDto? siteDetails;
@override@JsonKey(fromJson: _equipmentFromJson, includeToJson: false) final  EquipmentDetailsDto? equipmentDetails;
@override@JsonKey(fromJson: _reportFromJson, includeToJson: false) final  ReportDto? report;
// TODO(verify): item shape (was empty in the sample).
 final  List<Map<String, dynamic>> _parts;
// TODO(verify): item shape (was empty in the sample).
@override@JsonKey(fromJson: _rawList) List<Map<String, dynamic>> get parts {
  if (_parts is EqualUnmodifiableListView) return _parts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_parts);
}

@override@JsonKey(fromJson: asDouble) final  double? partsTotal;
@override@JsonKey(fromJson: asString) final  String? partsProductLine;
// TODO(verify): item shape (was empty in the sample).
 final  List<Map<String, dynamic>> _photos;
// TODO(verify): item shape (was empty in the sample).
@override@JsonKey(fromJson: _rawList) List<Map<String, dynamic>> get photos {
  if (_photos is EqualUnmodifiableListView) return _photos;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_photos);
}

/// Customer signature: null or `{signed_at, url}`.
@override@JsonKey(includeToJson: false) final  Object? signature;
/// Technician signature: null or `{signed_at, url}`.
@override@JsonKey(includeToJson: false) final  Object? technicianSignature;
/// `{basis, label, unit_on_amc, contract}`; parsed by [parseBilling].
@override@JsonKey(includeToJson: false) final  Object? billing;
// TODO(verify): job conversation exists; message shape unknown (was empty).
 final  List<Map<String, dynamic>> _conversation;
// TODO(verify): job conversation exists; message shape unknown (was empty).
@override@JsonKey(fromJson: _rawList) List<Map<String, dynamic>> get conversation {
  if (_conversation is EqualUnmodifiableListView) return _conversation;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_conversation);
}

 final  List<TimelineEntryDto> _timeline;
@override@JsonKey(fromJson: _timelineFromJson, includeToJson: false) List<TimelineEntryDto> get timeline {
  if (_timeline is EqualUnmodifiableListView) return _timeline;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_timeline);
}

@override@JsonKey(fromJson: _actionsFromJson, includeToJson: false) final  JobActionsDto actions;

/// Create a copy of JobDetailDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$JobDetailDtoCopyWith<_JobDetailDto> get copyWith => __$JobDetailDtoCopyWithImpl<_JobDetailDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$JobDetailDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _JobDetailDto&&(identical(other.job, job) || other.job == job)&&(identical(other.problemDescription, problemDescription) || other.problemDescription == problemDescription)&&(identical(other.requestedDate, requestedDate) || other.requestedDate == requestedDate)&&(identical(other.expectedDurationMinutes, expectedDurationMinutes) || other.expectedDurationMinutes == expectedDurationMinutes)&&(identical(other.dispatchedAt, dispatchedAt) || other.dispatchedAt == dispatchedAt)&&(identical(other.arrivedAt, arrivedAt) || other.arrivedAt == arrivedAt)&&(identical(other.startedAt, startedAt) || other.startedAt == startedAt)&&(identical(other.pausedAt, pausedAt) || other.pausedAt == pausedAt)&&(identical(other.pauseReason, pauseReason) || other.pauseReason == pauseReason)&&(identical(other.completedAt, completedAt) || other.completedAt == completedAt)&&(identical(other.jobType, jobType) || other.jobType == jobType)&&(identical(other.customerDetails, customerDetails) || other.customerDetails == customerDetails)&&(identical(other.siteDetails, siteDetails) || other.siteDetails == siteDetails)&&(identical(other.equipmentDetails, equipmentDetails) || other.equipmentDetails == equipmentDetails)&&(identical(other.report, report) || other.report == report)&&const DeepCollectionEquality().equals(other._parts, _parts)&&(identical(other.partsTotal, partsTotal) || other.partsTotal == partsTotal)&&(identical(other.partsProductLine, partsProductLine) || other.partsProductLine == partsProductLine)&&const DeepCollectionEquality().equals(other._photos, _photos)&&const DeepCollectionEquality().equals(other.signature, signature)&&const DeepCollectionEquality().equals(other.technicianSignature, technicianSignature)&&const DeepCollectionEquality().equals(other.billing, billing)&&const DeepCollectionEquality().equals(other._conversation, _conversation)&&const DeepCollectionEquality().equals(other._timeline, _timeline)&&(identical(other.actions, actions) || other.actions == actions));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,job,problemDescription,requestedDate,expectedDurationMinutes,dispatchedAt,arrivedAt,startedAt,pausedAt,pauseReason,completedAt,jobType,customerDetails,siteDetails,equipmentDetails,report,const DeepCollectionEquality().hash(_parts),partsTotal,partsProductLine,const DeepCollectionEquality().hash(_photos),const DeepCollectionEquality().hash(signature),const DeepCollectionEquality().hash(technicianSignature),const DeepCollectionEquality().hash(billing),const DeepCollectionEquality().hash(_conversation),const DeepCollectionEquality().hash(_timeline),actions]);

@override
String toString() {
  return 'JobDetailDto(job: $job, problemDescription: $problemDescription, requestedDate: $requestedDate, expectedDurationMinutes: $expectedDurationMinutes, dispatchedAt: $dispatchedAt, arrivedAt: $arrivedAt, startedAt: $startedAt, pausedAt: $pausedAt, pauseReason: $pauseReason, completedAt: $completedAt, jobType: $jobType, customerDetails: $customerDetails, siteDetails: $siteDetails, equipmentDetails: $equipmentDetails, report: $report, parts: $parts, partsTotal: $partsTotal, partsProductLine: $partsProductLine, photos: $photos, signature: $signature, technicianSignature: $technicianSignature, billing: $billing, conversation: $conversation, timeline: $timeline, actions: $actions)';
}


}

/// @nodoc
abstract mixin class _$JobDetailDtoCopyWith<$Res> implements $JobDetailDtoCopyWith<$Res> {
  factory _$JobDetailDtoCopyWith(_JobDetailDto value, $Res Function(_JobDetailDto) _then) = __$JobDetailDtoCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(readValue: _self, fromJson: _jobFromJson, includeToJson: false) JobDto job,@JsonKey(fromJson: asString) String? problemDescription,@JsonKey(fromJson: asDateTime) DateTime? requestedDate,@JsonKey(fromJson: asInt) int? expectedDurationMinutes,@JsonKey(fromJson: asDateTime) DateTime? dispatchedAt,@JsonKey(fromJson: asDateTime) DateTime? arrivedAt,@JsonKey(fromJson: asDateTime) DateTime? startedAt,@JsonKey(fromJson: asDateTime) DateTime? pausedAt,@JsonKey(fromJson: asString) String? pauseReason,@JsonKey(fromJson: asDateTime) DateTime? completedAt,@JsonKey(fromJson: _jobTypeFromJson, includeToJson: false) JobTypeDto? jobType,@JsonKey(fromJson: _customerFromJson, includeToJson: false) CustomerDetailsDto? customerDetails,@JsonKey(fromJson: _siteFromJson, includeToJson: false) SiteDetailsDto? siteDetails,@JsonKey(fromJson: _equipmentFromJson, includeToJson: false) EquipmentDetailsDto? equipmentDetails,@JsonKey(fromJson: _reportFromJson, includeToJson: false) ReportDto? report,@JsonKey(fromJson: _rawList) List<Map<String, dynamic>> parts,@JsonKey(fromJson: asDouble) double? partsTotal,@JsonKey(fromJson: asString) String? partsProductLine,@JsonKey(fromJson: _rawList) List<Map<String, dynamic>> photos,@JsonKey(includeToJson: false) Object? signature,@JsonKey(includeToJson: false) Object? technicianSignature,@JsonKey(includeToJson: false) Object? billing,@JsonKey(fromJson: _rawList) List<Map<String, dynamic>> conversation,@JsonKey(fromJson: _timelineFromJson, includeToJson: false) List<TimelineEntryDto> timeline,@JsonKey(fromJson: _actionsFromJson, includeToJson: false) JobActionsDto actions
});


@override $JobDtoCopyWith<$Res> get job;@override $JobTypeDtoCopyWith<$Res>? get jobType;@override $CustomerDetailsDtoCopyWith<$Res>? get customerDetails;@override $SiteDetailsDtoCopyWith<$Res>? get siteDetails;@override $EquipmentDetailsDtoCopyWith<$Res>? get equipmentDetails;@override $ReportDtoCopyWith<$Res>? get report;@override $JobActionsDtoCopyWith<$Res> get actions;

}
/// @nodoc
class __$JobDetailDtoCopyWithImpl<$Res>
    implements _$JobDetailDtoCopyWith<$Res> {
  __$JobDetailDtoCopyWithImpl(this._self, this._then);

  final _JobDetailDto _self;
  final $Res Function(_JobDetailDto) _then;

/// Create a copy of JobDetailDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? job = null,Object? problemDescription = freezed,Object? requestedDate = freezed,Object? expectedDurationMinutes = freezed,Object? dispatchedAt = freezed,Object? arrivedAt = freezed,Object? startedAt = freezed,Object? pausedAt = freezed,Object? pauseReason = freezed,Object? completedAt = freezed,Object? jobType = freezed,Object? customerDetails = freezed,Object? siteDetails = freezed,Object? equipmentDetails = freezed,Object? report = freezed,Object? parts = null,Object? partsTotal = freezed,Object? partsProductLine = freezed,Object? photos = null,Object? signature = freezed,Object? technicianSignature = freezed,Object? billing = freezed,Object? conversation = null,Object? timeline = null,Object? actions = null,}) {
  return _then(_JobDetailDto(
job: null == job ? _self.job : job // ignore: cast_nullable_to_non_nullable
as JobDto,problemDescription: freezed == problemDescription ? _self.problemDescription : problemDescription // ignore: cast_nullable_to_non_nullable
as String?,requestedDate: freezed == requestedDate ? _self.requestedDate : requestedDate // ignore: cast_nullable_to_non_nullable
as DateTime?,expectedDurationMinutes: freezed == expectedDurationMinutes ? _self.expectedDurationMinutes : expectedDurationMinutes // ignore: cast_nullable_to_non_nullable
as int?,dispatchedAt: freezed == dispatchedAt ? _self.dispatchedAt : dispatchedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,arrivedAt: freezed == arrivedAt ? _self.arrivedAt : arrivedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,startedAt: freezed == startedAt ? _self.startedAt : startedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,pausedAt: freezed == pausedAt ? _self.pausedAt : pausedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,pauseReason: freezed == pauseReason ? _self.pauseReason : pauseReason // ignore: cast_nullable_to_non_nullable
as String?,completedAt: freezed == completedAt ? _self.completedAt : completedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,jobType: freezed == jobType ? _self.jobType : jobType // ignore: cast_nullable_to_non_nullable
as JobTypeDto?,customerDetails: freezed == customerDetails ? _self.customerDetails : customerDetails // ignore: cast_nullable_to_non_nullable
as CustomerDetailsDto?,siteDetails: freezed == siteDetails ? _self.siteDetails : siteDetails // ignore: cast_nullable_to_non_nullable
as SiteDetailsDto?,equipmentDetails: freezed == equipmentDetails ? _self.equipmentDetails : equipmentDetails // ignore: cast_nullable_to_non_nullable
as EquipmentDetailsDto?,report: freezed == report ? _self.report : report // ignore: cast_nullable_to_non_nullable
as ReportDto?,parts: null == parts ? _self._parts : parts // ignore: cast_nullable_to_non_nullable
as List<Map<String, dynamic>>,partsTotal: freezed == partsTotal ? _self.partsTotal : partsTotal // ignore: cast_nullable_to_non_nullable
as double?,partsProductLine: freezed == partsProductLine ? _self.partsProductLine : partsProductLine // ignore: cast_nullable_to_non_nullable
as String?,photos: null == photos ? _self._photos : photos // ignore: cast_nullable_to_non_nullable
as List<Map<String, dynamic>>,signature: freezed == signature ? _self.signature : signature ,technicianSignature: freezed == technicianSignature ? _self.technicianSignature : technicianSignature ,billing: freezed == billing ? _self.billing : billing ,conversation: null == conversation ? _self._conversation : conversation // ignore: cast_nullable_to_non_nullable
as List<Map<String, dynamic>>,timeline: null == timeline ? _self._timeline : timeline // ignore: cast_nullable_to_non_nullable
as List<TimelineEntryDto>,actions: null == actions ? _self.actions : actions // ignore: cast_nullable_to_non_nullable
as JobActionsDto,
  ));
}

/// Create a copy of JobDetailDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$JobDtoCopyWith<$Res> get job {
  
  return $JobDtoCopyWith<$Res>(_self.job, (value) {
    return _then(_self.copyWith(job: value));
  });
}/// Create a copy of JobDetailDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$JobTypeDtoCopyWith<$Res>? get jobType {
    if (_self.jobType == null) {
    return null;
  }

  return $JobTypeDtoCopyWith<$Res>(_self.jobType!, (value) {
    return _then(_self.copyWith(jobType: value));
  });
}/// Create a copy of JobDetailDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CustomerDetailsDtoCopyWith<$Res>? get customerDetails {
    if (_self.customerDetails == null) {
    return null;
  }

  return $CustomerDetailsDtoCopyWith<$Res>(_self.customerDetails!, (value) {
    return _then(_self.copyWith(customerDetails: value));
  });
}/// Create a copy of JobDetailDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SiteDetailsDtoCopyWith<$Res>? get siteDetails {
    if (_self.siteDetails == null) {
    return null;
  }

  return $SiteDetailsDtoCopyWith<$Res>(_self.siteDetails!, (value) {
    return _then(_self.copyWith(siteDetails: value));
  });
}/// Create a copy of JobDetailDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$EquipmentDetailsDtoCopyWith<$Res>? get equipmentDetails {
    if (_self.equipmentDetails == null) {
    return null;
  }

  return $EquipmentDetailsDtoCopyWith<$Res>(_self.equipmentDetails!, (value) {
    return _then(_self.copyWith(equipmentDetails: value));
  });
}/// Create a copy of JobDetailDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ReportDtoCopyWith<$Res>? get report {
    if (_self.report == null) {
    return null;
  }

  return $ReportDtoCopyWith<$Res>(_self.report!, (value) {
    return _then(_self.copyWith(report: value));
  });
}/// Create a copy of JobDetailDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$JobActionsDtoCopyWith<$Res> get actions {
  
  return $JobActionsDtoCopyWith<$Res>(_self.actions, (value) {
    return _then(_self.copyWith(actions: value));
  });
}
}


/// @nodoc
mixin _$JobTypeDto {

@JsonKey(fromJson: asId) String get id;@JsonKey(fromJson: asString) String? get name;@JsonKey(fromJson: _boolFalse) bool get requiresSignature;
/// Create a copy of JobTypeDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$JobTypeDtoCopyWith<JobTypeDto> get copyWith => _$JobTypeDtoCopyWithImpl<JobTypeDto>(this as JobTypeDto, _$identity);

  /// Serializes this JobTypeDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is JobTypeDto&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.requiresSignature, requiresSignature) || other.requiresSignature == requiresSignature));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,requiresSignature);

@override
String toString() {
  return 'JobTypeDto(id: $id, name: $name, requiresSignature: $requiresSignature)';
}


}

/// @nodoc
abstract mixin class $JobTypeDtoCopyWith<$Res>  {
  factory $JobTypeDtoCopyWith(JobTypeDto value, $Res Function(JobTypeDto) _then) = _$JobTypeDtoCopyWithImpl;
@useResult
$Res call({
@JsonKey(fromJson: asId) String id,@JsonKey(fromJson: asString) String? name,@JsonKey(fromJson: _boolFalse) bool requiresSignature
});




}
/// @nodoc
class _$JobTypeDtoCopyWithImpl<$Res>
    implements $JobTypeDtoCopyWith<$Res> {
  _$JobTypeDtoCopyWithImpl(this._self, this._then);

  final JobTypeDto _self;
  final $Res Function(JobTypeDto) _then;

/// Create a copy of JobTypeDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = freezed,Object? requiresSignature = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,requiresSignature: null == requiresSignature ? _self.requiresSignature : requiresSignature // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [JobTypeDto].
extension JobTypeDtoPatterns on JobTypeDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _JobTypeDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _JobTypeDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _JobTypeDto value)  $default,){
final _that = this;
switch (_that) {
case _JobTypeDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _JobTypeDto value)?  $default,){
final _that = this;
switch (_that) {
case _JobTypeDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(fromJson: asId)  String id, @JsonKey(fromJson: asString)  String? name, @JsonKey(fromJson: _boolFalse)  bool requiresSignature)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _JobTypeDto() when $default != null:
return $default(_that.id,_that.name,_that.requiresSignature);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(fromJson: asId)  String id, @JsonKey(fromJson: asString)  String? name, @JsonKey(fromJson: _boolFalse)  bool requiresSignature)  $default,) {final _that = this;
switch (_that) {
case _JobTypeDto():
return $default(_that.id,_that.name,_that.requiresSignature);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(fromJson: asId)  String id, @JsonKey(fromJson: asString)  String? name, @JsonKey(fromJson: _boolFalse)  bool requiresSignature)?  $default,) {final _that = this;
switch (_that) {
case _JobTypeDto() when $default != null:
return $default(_that.id,_that.name,_that.requiresSignature);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _JobTypeDto implements JobTypeDto {
  const _JobTypeDto({@JsonKey(fromJson: asId) this.id = '', @JsonKey(fromJson: asString) this.name, @JsonKey(fromJson: _boolFalse) this.requiresSignature = false});
  factory _JobTypeDto.fromJson(Map<String, dynamic> json) => _$JobTypeDtoFromJson(json);

@override@JsonKey(fromJson: asId) final  String id;
@override@JsonKey(fromJson: asString) final  String? name;
@override@JsonKey(fromJson: _boolFalse) final  bool requiresSignature;

/// Create a copy of JobTypeDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$JobTypeDtoCopyWith<_JobTypeDto> get copyWith => __$JobTypeDtoCopyWithImpl<_JobTypeDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$JobTypeDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _JobTypeDto&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.requiresSignature, requiresSignature) || other.requiresSignature == requiresSignature));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,requiresSignature);

@override
String toString() {
  return 'JobTypeDto(id: $id, name: $name, requiresSignature: $requiresSignature)';
}


}

/// @nodoc
abstract mixin class _$JobTypeDtoCopyWith<$Res> implements $JobTypeDtoCopyWith<$Res> {
  factory _$JobTypeDtoCopyWith(_JobTypeDto value, $Res Function(_JobTypeDto) _then) = __$JobTypeDtoCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(fromJson: asId) String id,@JsonKey(fromJson: asString) String? name,@JsonKey(fromJson: _boolFalse) bool requiresSignature
});




}
/// @nodoc
class __$JobTypeDtoCopyWithImpl<$Res>
    implements _$JobTypeDtoCopyWith<$Res> {
  __$JobTypeDtoCopyWithImpl(this._self, this._then);

  final _JobTypeDto _self;
  final $Res Function(_JobTypeDto) _then;

/// Create a copy of JobTypeDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = freezed,Object? requiresSignature = null,}) {
  return _then(_JobTypeDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,requiresSignature: null == requiresSignature ? _self.requiresSignature : requiresSignature // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$CustomerDetailsDto {

@JsonKey(fromJson: asString) String? get company;@JsonKey(fromJson: asString) String? get name;@JsonKey(fromJson: asString) String? get phone;@JsonKey(fromJson: asString) String? get contact;
/// Create a copy of CustomerDetailsDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CustomerDetailsDtoCopyWith<CustomerDetailsDto> get copyWith => _$CustomerDetailsDtoCopyWithImpl<CustomerDetailsDto>(this as CustomerDetailsDto, _$identity);

  /// Serializes this CustomerDetailsDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CustomerDetailsDto&&(identical(other.company, company) || other.company == company)&&(identical(other.name, name) || other.name == name)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.contact, contact) || other.contact == contact));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,company,name,phone,contact);

@override
String toString() {
  return 'CustomerDetailsDto(company: $company, name: $name, phone: $phone, contact: $contact)';
}


}

/// @nodoc
abstract mixin class $CustomerDetailsDtoCopyWith<$Res>  {
  factory $CustomerDetailsDtoCopyWith(CustomerDetailsDto value, $Res Function(CustomerDetailsDto) _then) = _$CustomerDetailsDtoCopyWithImpl;
@useResult
$Res call({
@JsonKey(fromJson: asString) String? company,@JsonKey(fromJson: asString) String? name,@JsonKey(fromJson: asString) String? phone,@JsonKey(fromJson: asString) String? contact
});




}
/// @nodoc
class _$CustomerDetailsDtoCopyWithImpl<$Res>
    implements $CustomerDetailsDtoCopyWith<$Res> {
  _$CustomerDetailsDtoCopyWithImpl(this._self, this._then);

  final CustomerDetailsDto _self;
  final $Res Function(CustomerDetailsDto) _then;

/// Create a copy of CustomerDetailsDto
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


/// Adds pattern-matching-related methods to [CustomerDetailsDto].
extension CustomerDetailsDtoPatterns on CustomerDetailsDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CustomerDetailsDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CustomerDetailsDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CustomerDetailsDto value)  $default,){
final _that = this;
switch (_that) {
case _CustomerDetailsDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CustomerDetailsDto value)?  $default,){
final _that = this;
switch (_that) {
case _CustomerDetailsDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(fromJson: asString)  String? company, @JsonKey(fromJson: asString)  String? name, @JsonKey(fromJson: asString)  String? phone, @JsonKey(fromJson: asString)  String? contact)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CustomerDetailsDto() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(fromJson: asString)  String? company, @JsonKey(fromJson: asString)  String? name, @JsonKey(fromJson: asString)  String? phone, @JsonKey(fromJson: asString)  String? contact)  $default,) {final _that = this;
switch (_that) {
case _CustomerDetailsDto():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(fromJson: asString)  String? company, @JsonKey(fromJson: asString)  String? name, @JsonKey(fromJson: asString)  String? phone, @JsonKey(fromJson: asString)  String? contact)?  $default,) {final _that = this;
switch (_that) {
case _CustomerDetailsDto() when $default != null:
return $default(_that.company,_that.name,_that.phone,_that.contact);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CustomerDetailsDto implements CustomerDetailsDto {
  const _CustomerDetailsDto({@JsonKey(fromJson: asString) this.company, @JsonKey(fromJson: asString) this.name, @JsonKey(fromJson: asString) this.phone, @JsonKey(fromJson: asString) this.contact});
  factory _CustomerDetailsDto.fromJson(Map<String, dynamic> json) => _$CustomerDetailsDtoFromJson(json);

@override@JsonKey(fromJson: asString) final  String? company;
@override@JsonKey(fromJson: asString) final  String? name;
@override@JsonKey(fromJson: asString) final  String? phone;
@override@JsonKey(fromJson: asString) final  String? contact;

/// Create a copy of CustomerDetailsDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CustomerDetailsDtoCopyWith<_CustomerDetailsDto> get copyWith => __$CustomerDetailsDtoCopyWithImpl<_CustomerDetailsDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CustomerDetailsDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CustomerDetailsDto&&(identical(other.company, company) || other.company == company)&&(identical(other.name, name) || other.name == name)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.contact, contact) || other.contact == contact));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,company,name,phone,contact);

@override
String toString() {
  return 'CustomerDetailsDto(company: $company, name: $name, phone: $phone, contact: $contact)';
}


}

/// @nodoc
abstract mixin class _$CustomerDetailsDtoCopyWith<$Res> implements $CustomerDetailsDtoCopyWith<$Res> {
  factory _$CustomerDetailsDtoCopyWith(_CustomerDetailsDto value, $Res Function(_CustomerDetailsDto) _then) = __$CustomerDetailsDtoCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(fromJson: asString) String? company,@JsonKey(fromJson: asString) String? name,@JsonKey(fromJson: asString) String? phone,@JsonKey(fromJson: asString) String? contact
});




}
/// @nodoc
class __$CustomerDetailsDtoCopyWithImpl<$Res>
    implements _$CustomerDetailsDtoCopyWith<$Res> {
  __$CustomerDetailsDtoCopyWithImpl(this._self, this._then);

  final _CustomerDetailsDto _self;
  final $Res Function(_CustomerDetailsDto) _then;

/// Create a copy of CustomerDetailsDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? company = freezed,Object? name = freezed,Object? phone = freezed,Object? contact = freezed,}) {
  return _then(_CustomerDetailsDto(
company: freezed == company ? _self.company : company // ignore: cast_nullable_to_non_nullable
as String?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,contact: freezed == contact ? _self.contact : contact // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$SiteDetailsDto {

@JsonKey(fromJson: asString) String? get name;@JsonKey(fromJson: asString) String? get address;@JsonKey(fromJson: asString) String? get town;@JsonKey(fromJson: asDouble) double? get latitude;@JsonKey(fromJson: asDouble) double? get longitude;@JsonKey(fromJson: asString) String? get notes;@JsonKey(fromJson: asString) String? get mapsUrl;
/// Create a copy of SiteDetailsDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SiteDetailsDtoCopyWith<SiteDetailsDto> get copyWith => _$SiteDetailsDtoCopyWithImpl<SiteDetailsDto>(this as SiteDetailsDto, _$identity);

  /// Serializes this SiteDetailsDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SiteDetailsDto&&(identical(other.name, name) || other.name == name)&&(identical(other.address, address) || other.address == address)&&(identical(other.town, town) || other.town == town)&&(identical(other.latitude, latitude) || other.latitude == latitude)&&(identical(other.longitude, longitude) || other.longitude == longitude)&&(identical(other.notes, notes) || other.notes == notes)&&(identical(other.mapsUrl, mapsUrl) || other.mapsUrl == mapsUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,name,address,town,latitude,longitude,notes,mapsUrl);

@override
String toString() {
  return 'SiteDetailsDto(name: $name, address: $address, town: $town, latitude: $latitude, longitude: $longitude, notes: $notes, mapsUrl: $mapsUrl)';
}


}

/// @nodoc
abstract mixin class $SiteDetailsDtoCopyWith<$Res>  {
  factory $SiteDetailsDtoCopyWith(SiteDetailsDto value, $Res Function(SiteDetailsDto) _then) = _$SiteDetailsDtoCopyWithImpl;
@useResult
$Res call({
@JsonKey(fromJson: asString) String? name,@JsonKey(fromJson: asString) String? address,@JsonKey(fromJson: asString) String? town,@JsonKey(fromJson: asDouble) double? latitude,@JsonKey(fromJson: asDouble) double? longitude,@JsonKey(fromJson: asString) String? notes,@JsonKey(fromJson: asString) String? mapsUrl
});




}
/// @nodoc
class _$SiteDetailsDtoCopyWithImpl<$Res>
    implements $SiteDetailsDtoCopyWith<$Res> {
  _$SiteDetailsDtoCopyWithImpl(this._self, this._then);

  final SiteDetailsDto _self;
  final $Res Function(SiteDetailsDto) _then;

/// Create a copy of SiteDetailsDto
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


/// Adds pattern-matching-related methods to [SiteDetailsDto].
extension SiteDetailsDtoPatterns on SiteDetailsDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SiteDetailsDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SiteDetailsDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SiteDetailsDto value)  $default,){
final _that = this;
switch (_that) {
case _SiteDetailsDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SiteDetailsDto value)?  $default,){
final _that = this;
switch (_that) {
case _SiteDetailsDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(fromJson: asString)  String? name, @JsonKey(fromJson: asString)  String? address, @JsonKey(fromJson: asString)  String? town, @JsonKey(fromJson: asDouble)  double? latitude, @JsonKey(fromJson: asDouble)  double? longitude, @JsonKey(fromJson: asString)  String? notes, @JsonKey(fromJson: asString)  String? mapsUrl)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SiteDetailsDto() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(fromJson: asString)  String? name, @JsonKey(fromJson: asString)  String? address, @JsonKey(fromJson: asString)  String? town, @JsonKey(fromJson: asDouble)  double? latitude, @JsonKey(fromJson: asDouble)  double? longitude, @JsonKey(fromJson: asString)  String? notes, @JsonKey(fromJson: asString)  String? mapsUrl)  $default,) {final _that = this;
switch (_that) {
case _SiteDetailsDto():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(fromJson: asString)  String? name, @JsonKey(fromJson: asString)  String? address, @JsonKey(fromJson: asString)  String? town, @JsonKey(fromJson: asDouble)  double? latitude, @JsonKey(fromJson: asDouble)  double? longitude, @JsonKey(fromJson: asString)  String? notes, @JsonKey(fromJson: asString)  String? mapsUrl)?  $default,) {final _that = this;
switch (_that) {
case _SiteDetailsDto() when $default != null:
return $default(_that.name,_that.address,_that.town,_that.latitude,_that.longitude,_that.notes,_that.mapsUrl);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SiteDetailsDto implements SiteDetailsDto {
  const _SiteDetailsDto({@JsonKey(fromJson: asString) this.name, @JsonKey(fromJson: asString) this.address, @JsonKey(fromJson: asString) this.town, @JsonKey(fromJson: asDouble) this.latitude, @JsonKey(fromJson: asDouble) this.longitude, @JsonKey(fromJson: asString) this.notes, @JsonKey(fromJson: asString) this.mapsUrl});
  factory _SiteDetailsDto.fromJson(Map<String, dynamic> json) => _$SiteDetailsDtoFromJson(json);

@override@JsonKey(fromJson: asString) final  String? name;
@override@JsonKey(fromJson: asString) final  String? address;
@override@JsonKey(fromJson: asString) final  String? town;
@override@JsonKey(fromJson: asDouble) final  double? latitude;
@override@JsonKey(fromJson: asDouble) final  double? longitude;
@override@JsonKey(fromJson: asString) final  String? notes;
@override@JsonKey(fromJson: asString) final  String? mapsUrl;

/// Create a copy of SiteDetailsDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SiteDetailsDtoCopyWith<_SiteDetailsDto> get copyWith => __$SiteDetailsDtoCopyWithImpl<_SiteDetailsDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SiteDetailsDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SiteDetailsDto&&(identical(other.name, name) || other.name == name)&&(identical(other.address, address) || other.address == address)&&(identical(other.town, town) || other.town == town)&&(identical(other.latitude, latitude) || other.latitude == latitude)&&(identical(other.longitude, longitude) || other.longitude == longitude)&&(identical(other.notes, notes) || other.notes == notes)&&(identical(other.mapsUrl, mapsUrl) || other.mapsUrl == mapsUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,name,address,town,latitude,longitude,notes,mapsUrl);

@override
String toString() {
  return 'SiteDetailsDto(name: $name, address: $address, town: $town, latitude: $latitude, longitude: $longitude, notes: $notes, mapsUrl: $mapsUrl)';
}


}

/// @nodoc
abstract mixin class _$SiteDetailsDtoCopyWith<$Res> implements $SiteDetailsDtoCopyWith<$Res> {
  factory _$SiteDetailsDtoCopyWith(_SiteDetailsDto value, $Res Function(_SiteDetailsDto) _then) = __$SiteDetailsDtoCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(fromJson: asString) String? name,@JsonKey(fromJson: asString) String? address,@JsonKey(fromJson: asString) String? town,@JsonKey(fromJson: asDouble) double? latitude,@JsonKey(fromJson: asDouble) double? longitude,@JsonKey(fromJson: asString) String? notes,@JsonKey(fromJson: asString) String? mapsUrl
});




}
/// @nodoc
class __$SiteDetailsDtoCopyWithImpl<$Res>
    implements _$SiteDetailsDtoCopyWith<$Res> {
  __$SiteDetailsDtoCopyWithImpl(this._self, this._then);

  final _SiteDetailsDto _self;
  final $Res Function(_SiteDetailsDto) _then;

/// Create a copy of SiteDetailsDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = freezed,Object? address = freezed,Object? town = freezed,Object? latitude = freezed,Object? longitude = freezed,Object? notes = freezed,Object? mapsUrl = freezed,}) {
  return _then(_SiteDetailsDto(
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
mixin _$EquipmentDetailsDto {

@JsonKey(fromJson: asId) String get id;@JsonKey(fromJson: asString) String? get name;@JsonKey(fromJson: asString) String? get serialNumber;@JsonKey(fromJson: asString) String? get model;@JsonKey(fromJson: asString) String? get manufacturer;@JsonKey(fromJson: asString) String? get productLine;
/// Create a copy of EquipmentDetailsDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EquipmentDetailsDtoCopyWith<EquipmentDetailsDto> get copyWith => _$EquipmentDetailsDtoCopyWithImpl<EquipmentDetailsDto>(this as EquipmentDetailsDto, _$identity);

  /// Serializes this EquipmentDetailsDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EquipmentDetailsDto&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.serialNumber, serialNumber) || other.serialNumber == serialNumber)&&(identical(other.model, model) || other.model == model)&&(identical(other.manufacturer, manufacturer) || other.manufacturer == manufacturer)&&(identical(other.productLine, productLine) || other.productLine == productLine));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,serialNumber,model,manufacturer,productLine);

@override
String toString() {
  return 'EquipmentDetailsDto(id: $id, name: $name, serialNumber: $serialNumber, model: $model, manufacturer: $manufacturer, productLine: $productLine)';
}


}

/// @nodoc
abstract mixin class $EquipmentDetailsDtoCopyWith<$Res>  {
  factory $EquipmentDetailsDtoCopyWith(EquipmentDetailsDto value, $Res Function(EquipmentDetailsDto) _then) = _$EquipmentDetailsDtoCopyWithImpl;
@useResult
$Res call({
@JsonKey(fromJson: asId) String id,@JsonKey(fromJson: asString) String? name,@JsonKey(fromJson: asString) String? serialNumber,@JsonKey(fromJson: asString) String? model,@JsonKey(fromJson: asString) String? manufacturer,@JsonKey(fromJson: asString) String? productLine
});




}
/// @nodoc
class _$EquipmentDetailsDtoCopyWithImpl<$Res>
    implements $EquipmentDetailsDtoCopyWith<$Res> {
  _$EquipmentDetailsDtoCopyWithImpl(this._self, this._then);

  final EquipmentDetailsDto _self;
  final $Res Function(EquipmentDetailsDto) _then;

/// Create a copy of EquipmentDetailsDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = freezed,Object? serialNumber = freezed,Object? model = freezed,Object? manufacturer = freezed,Object? productLine = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,serialNumber: freezed == serialNumber ? _self.serialNumber : serialNumber // ignore: cast_nullable_to_non_nullable
as String?,model: freezed == model ? _self.model : model // ignore: cast_nullable_to_non_nullable
as String?,manufacturer: freezed == manufacturer ? _self.manufacturer : manufacturer // ignore: cast_nullable_to_non_nullable
as String?,productLine: freezed == productLine ? _self.productLine : productLine // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [EquipmentDetailsDto].
extension EquipmentDetailsDtoPatterns on EquipmentDetailsDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _EquipmentDetailsDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _EquipmentDetailsDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _EquipmentDetailsDto value)  $default,){
final _that = this;
switch (_that) {
case _EquipmentDetailsDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _EquipmentDetailsDto value)?  $default,){
final _that = this;
switch (_that) {
case _EquipmentDetailsDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(fromJson: asId)  String id, @JsonKey(fromJson: asString)  String? name, @JsonKey(fromJson: asString)  String? serialNumber, @JsonKey(fromJson: asString)  String? model, @JsonKey(fromJson: asString)  String? manufacturer, @JsonKey(fromJson: asString)  String? productLine)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _EquipmentDetailsDto() when $default != null:
return $default(_that.id,_that.name,_that.serialNumber,_that.model,_that.manufacturer,_that.productLine);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(fromJson: asId)  String id, @JsonKey(fromJson: asString)  String? name, @JsonKey(fromJson: asString)  String? serialNumber, @JsonKey(fromJson: asString)  String? model, @JsonKey(fromJson: asString)  String? manufacturer, @JsonKey(fromJson: asString)  String? productLine)  $default,) {final _that = this;
switch (_that) {
case _EquipmentDetailsDto():
return $default(_that.id,_that.name,_that.serialNumber,_that.model,_that.manufacturer,_that.productLine);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(fromJson: asId)  String id, @JsonKey(fromJson: asString)  String? name, @JsonKey(fromJson: asString)  String? serialNumber, @JsonKey(fromJson: asString)  String? model, @JsonKey(fromJson: asString)  String? manufacturer, @JsonKey(fromJson: asString)  String? productLine)?  $default,) {final _that = this;
switch (_that) {
case _EquipmentDetailsDto() when $default != null:
return $default(_that.id,_that.name,_that.serialNumber,_that.model,_that.manufacturer,_that.productLine);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _EquipmentDetailsDto implements EquipmentDetailsDto {
  const _EquipmentDetailsDto({@JsonKey(fromJson: asId) this.id = '', @JsonKey(fromJson: asString) this.name, @JsonKey(fromJson: asString) this.serialNumber, @JsonKey(fromJson: asString) this.model, @JsonKey(fromJson: asString) this.manufacturer, @JsonKey(fromJson: asString) this.productLine});
  factory _EquipmentDetailsDto.fromJson(Map<String, dynamic> json) => _$EquipmentDetailsDtoFromJson(json);

@override@JsonKey(fromJson: asId) final  String id;
@override@JsonKey(fromJson: asString) final  String? name;
@override@JsonKey(fromJson: asString) final  String? serialNumber;
@override@JsonKey(fromJson: asString) final  String? model;
@override@JsonKey(fromJson: asString) final  String? manufacturer;
@override@JsonKey(fromJson: asString) final  String? productLine;

/// Create a copy of EquipmentDetailsDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$EquipmentDetailsDtoCopyWith<_EquipmentDetailsDto> get copyWith => __$EquipmentDetailsDtoCopyWithImpl<_EquipmentDetailsDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$EquipmentDetailsDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _EquipmentDetailsDto&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.serialNumber, serialNumber) || other.serialNumber == serialNumber)&&(identical(other.model, model) || other.model == model)&&(identical(other.manufacturer, manufacturer) || other.manufacturer == manufacturer)&&(identical(other.productLine, productLine) || other.productLine == productLine));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,serialNumber,model,manufacturer,productLine);

@override
String toString() {
  return 'EquipmentDetailsDto(id: $id, name: $name, serialNumber: $serialNumber, model: $model, manufacturer: $manufacturer, productLine: $productLine)';
}


}

/// @nodoc
abstract mixin class _$EquipmentDetailsDtoCopyWith<$Res> implements $EquipmentDetailsDtoCopyWith<$Res> {
  factory _$EquipmentDetailsDtoCopyWith(_EquipmentDetailsDto value, $Res Function(_EquipmentDetailsDto) _then) = __$EquipmentDetailsDtoCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(fromJson: asId) String id,@JsonKey(fromJson: asString) String? name,@JsonKey(fromJson: asString) String? serialNumber,@JsonKey(fromJson: asString) String? model,@JsonKey(fromJson: asString) String? manufacturer,@JsonKey(fromJson: asString) String? productLine
});




}
/// @nodoc
class __$EquipmentDetailsDtoCopyWithImpl<$Res>
    implements _$EquipmentDetailsDtoCopyWith<$Res> {
  __$EquipmentDetailsDtoCopyWithImpl(this._self, this._then);

  final _EquipmentDetailsDto _self;
  final $Res Function(_EquipmentDetailsDto) _then;

/// Create a copy of EquipmentDetailsDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = freezed,Object? serialNumber = freezed,Object? model = freezed,Object? manufacturer = freezed,Object? productLine = freezed,}) {
  return _then(_EquipmentDetailsDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,serialNumber: freezed == serialNumber ? _self.serialNumber : serialNumber // ignore: cast_nullable_to_non_nullable
as String?,model: freezed == model ? _self.model : model // ignore: cast_nullable_to_non_nullable
as String?,manufacturer: freezed == manufacturer ? _self.manufacturer : manufacturer // ignore: cast_nullable_to_non_nullable
as String?,productLine: freezed == productLine ? _self.productLine : productLine // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$ReportDto {

@JsonKey(fromJson: asString) String? get technicianNotes;@JsonKey(fromJson: asString) String? get technicianRecommendation;@JsonKey(fromJson: asString) String? get customerComments;@JsonKey(fromJson: asInt) int? get travelMinutes;@JsonKey(fromJson: asInt) int? get workMinutes;@JsonKey(fromJson: asInt) int? get breakMinutes;@JsonKey(fromJson: _optionalId) String? get subJobId;@JsonKey(includeToJson: false) Object? get subJobOptions;@JsonKey(fromJson: _boolFalse) bool get subJobRequired;@JsonKey(fromJson: asString) String? get workLocation;@JsonKey(fromJson: asString) String? get workLocationSuggestion;@JsonKey(fromJson: asDouble) double? get workLatitude;@JsonKey(fromJson: asDouble) double? get workLongitude;/// The job type's report template: `[{id, label, key, type, options, required, answer}]`.
@JsonKey(fromJson: _rawList) List<Map<String, dynamic>> get fields;
/// Create a copy of ReportDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReportDtoCopyWith<ReportDto> get copyWith => _$ReportDtoCopyWithImpl<ReportDto>(this as ReportDto, _$identity);

  /// Serializes this ReportDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReportDto&&(identical(other.technicianNotes, technicianNotes) || other.technicianNotes == technicianNotes)&&(identical(other.technicianRecommendation, technicianRecommendation) || other.technicianRecommendation == technicianRecommendation)&&(identical(other.customerComments, customerComments) || other.customerComments == customerComments)&&(identical(other.travelMinutes, travelMinutes) || other.travelMinutes == travelMinutes)&&(identical(other.workMinutes, workMinutes) || other.workMinutes == workMinutes)&&(identical(other.breakMinutes, breakMinutes) || other.breakMinutes == breakMinutes)&&(identical(other.subJobId, subJobId) || other.subJobId == subJobId)&&const DeepCollectionEquality().equals(other.subJobOptions, subJobOptions)&&(identical(other.subJobRequired, subJobRequired) || other.subJobRequired == subJobRequired)&&(identical(other.workLocation, workLocation) || other.workLocation == workLocation)&&(identical(other.workLocationSuggestion, workLocationSuggestion) || other.workLocationSuggestion == workLocationSuggestion)&&(identical(other.workLatitude, workLatitude) || other.workLatitude == workLatitude)&&(identical(other.workLongitude, workLongitude) || other.workLongitude == workLongitude)&&const DeepCollectionEquality().equals(other.fields, fields));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,technicianNotes,technicianRecommendation,customerComments,travelMinutes,workMinutes,breakMinutes,subJobId,const DeepCollectionEquality().hash(subJobOptions),subJobRequired,workLocation,workLocationSuggestion,workLatitude,workLongitude,const DeepCollectionEquality().hash(fields));

@override
String toString() {
  return 'ReportDto(technicianNotes: $technicianNotes, technicianRecommendation: $technicianRecommendation, customerComments: $customerComments, travelMinutes: $travelMinutes, workMinutes: $workMinutes, breakMinutes: $breakMinutes, subJobId: $subJobId, subJobOptions: $subJobOptions, subJobRequired: $subJobRequired, workLocation: $workLocation, workLocationSuggestion: $workLocationSuggestion, workLatitude: $workLatitude, workLongitude: $workLongitude, fields: $fields)';
}


}

/// @nodoc
abstract mixin class $ReportDtoCopyWith<$Res>  {
  factory $ReportDtoCopyWith(ReportDto value, $Res Function(ReportDto) _then) = _$ReportDtoCopyWithImpl;
@useResult
$Res call({
@JsonKey(fromJson: asString) String? technicianNotes,@JsonKey(fromJson: asString) String? technicianRecommendation,@JsonKey(fromJson: asString) String? customerComments,@JsonKey(fromJson: asInt) int? travelMinutes,@JsonKey(fromJson: asInt) int? workMinutes,@JsonKey(fromJson: asInt) int? breakMinutes,@JsonKey(fromJson: _optionalId) String? subJobId,@JsonKey(includeToJson: false) Object? subJobOptions,@JsonKey(fromJson: _boolFalse) bool subJobRequired,@JsonKey(fromJson: asString) String? workLocation,@JsonKey(fromJson: asString) String? workLocationSuggestion,@JsonKey(fromJson: asDouble) double? workLatitude,@JsonKey(fromJson: asDouble) double? workLongitude,@JsonKey(fromJson: _rawList) List<Map<String, dynamic>> fields
});




}
/// @nodoc
class _$ReportDtoCopyWithImpl<$Res>
    implements $ReportDtoCopyWith<$Res> {
  _$ReportDtoCopyWithImpl(this._self, this._then);

  final ReportDto _self;
  final $Res Function(ReportDto) _then;

/// Create a copy of ReportDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? technicianNotes = freezed,Object? technicianRecommendation = freezed,Object? customerComments = freezed,Object? travelMinutes = freezed,Object? workMinutes = freezed,Object? breakMinutes = freezed,Object? subJobId = freezed,Object? subJobOptions = freezed,Object? subJobRequired = null,Object? workLocation = freezed,Object? workLocationSuggestion = freezed,Object? workLatitude = freezed,Object? workLongitude = freezed,Object? fields = null,}) {
  return _then(_self.copyWith(
technicianNotes: freezed == technicianNotes ? _self.technicianNotes : technicianNotes // ignore: cast_nullable_to_non_nullable
as String?,technicianRecommendation: freezed == technicianRecommendation ? _self.technicianRecommendation : technicianRecommendation // ignore: cast_nullable_to_non_nullable
as String?,customerComments: freezed == customerComments ? _self.customerComments : customerComments // ignore: cast_nullable_to_non_nullable
as String?,travelMinutes: freezed == travelMinutes ? _self.travelMinutes : travelMinutes // ignore: cast_nullable_to_non_nullable
as int?,workMinutes: freezed == workMinutes ? _self.workMinutes : workMinutes // ignore: cast_nullable_to_non_nullable
as int?,breakMinutes: freezed == breakMinutes ? _self.breakMinutes : breakMinutes // ignore: cast_nullable_to_non_nullable
as int?,subJobId: freezed == subJobId ? _self.subJobId : subJobId // ignore: cast_nullable_to_non_nullable
as String?,subJobOptions: freezed == subJobOptions ? _self.subJobOptions : subJobOptions ,subJobRequired: null == subJobRequired ? _self.subJobRequired : subJobRequired // ignore: cast_nullable_to_non_nullable
as bool,workLocation: freezed == workLocation ? _self.workLocation : workLocation // ignore: cast_nullable_to_non_nullable
as String?,workLocationSuggestion: freezed == workLocationSuggestion ? _self.workLocationSuggestion : workLocationSuggestion // ignore: cast_nullable_to_non_nullable
as String?,workLatitude: freezed == workLatitude ? _self.workLatitude : workLatitude // ignore: cast_nullable_to_non_nullable
as double?,workLongitude: freezed == workLongitude ? _self.workLongitude : workLongitude // ignore: cast_nullable_to_non_nullable
as double?,fields: null == fields ? _self.fields : fields // ignore: cast_nullable_to_non_nullable
as List<Map<String, dynamic>>,
  ));
}

}


/// Adds pattern-matching-related methods to [ReportDto].
extension ReportDtoPatterns on ReportDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ReportDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ReportDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ReportDto value)  $default,){
final _that = this;
switch (_that) {
case _ReportDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ReportDto value)?  $default,){
final _that = this;
switch (_that) {
case _ReportDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(fromJson: asString)  String? technicianNotes, @JsonKey(fromJson: asString)  String? technicianRecommendation, @JsonKey(fromJson: asString)  String? customerComments, @JsonKey(fromJson: asInt)  int? travelMinutes, @JsonKey(fromJson: asInt)  int? workMinutes, @JsonKey(fromJson: asInt)  int? breakMinutes, @JsonKey(fromJson: _optionalId)  String? subJobId, @JsonKey(includeToJson: false)  Object? subJobOptions, @JsonKey(fromJson: _boolFalse)  bool subJobRequired, @JsonKey(fromJson: asString)  String? workLocation, @JsonKey(fromJson: asString)  String? workLocationSuggestion, @JsonKey(fromJson: asDouble)  double? workLatitude, @JsonKey(fromJson: asDouble)  double? workLongitude, @JsonKey(fromJson: _rawList)  List<Map<String, dynamic>> fields)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ReportDto() when $default != null:
return $default(_that.technicianNotes,_that.technicianRecommendation,_that.customerComments,_that.travelMinutes,_that.workMinutes,_that.breakMinutes,_that.subJobId,_that.subJobOptions,_that.subJobRequired,_that.workLocation,_that.workLocationSuggestion,_that.workLatitude,_that.workLongitude,_that.fields);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(fromJson: asString)  String? technicianNotes, @JsonKey(fromJson: asString)  String? technicianRecommendation, @JsonKey(fromJson: asString)  String? customerComments, @JsonKey(fromJson: asInt)  int? travelMinutes, @JsonKey(fromJson: asInt)  int? workMinutes, @JsonKey(fromJson: asInt)  int? breakMinutes, @JsonKey(fromJson: _optionalId)  String? subJobId, @JsonKey(includeToJson: false)  Object? subJobOptions, @JsonKey(fromJson: _boolFalse)  bool subJobRequired, @JsonKey(fromJson: asString)  String? workLocation, @JsonKey(fromJson: asString)  String? workLocationSuggestion, @JsonKey(fromJson: asDouble)  double? workLatitude, @JsonKey(fromJson: asDouble)  double? workLongitude, @JsonKey(fromJson: _rawList)  List<Map<String, dynamic>> fields)  $default,) {final _that = this;
switch (_that) {
case _ReportDto():
return $default(_that.technicianNotes,_that.technicianRecommendation,_that.customerComments,_that.travelMinutes,_that.workMinutes,_that.breakMinutes,_that.subJobId,_that.subJobOptions,_that.subJobRequired,_that.workLocation,_that.workLocationSuggestion,_that.workLatitude,_that.workLongitude,_that.fields);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(fromJson: asString)  String? technicianNotes, @JsonKey(fromJson: asString)  String? technicianRecommendation, @JsonKey(fromJson: asString)  String? customerComments, @JsonKey(fromJson: asInt)  int? travelMinutes, @JsonKey(fromJson: asInt)  int? workMinutes, @JsonKey(fromJson: asInt)  int? breakMinutes, @JsonKey(fromJson: _optionalId)  String? subJobId, @JsonKey(includeToJson: false)  Object? subJobOptions, @JsonKey(fromJson: _boolFalse)  bool subJobRequired, @JsonKey(fromJson: asString)  String? workLocation, @JsonKey(fromJson: asString)  String? workLocationSuggestion, @JsonKey(fromJson: asDouble)  double? workLatitude, @JsonKey(fromJson: asDouble)  double? workLongitude, @JsonKey(fromJson: _rawList)  List<Map<String, dynamic>> fields)?  $default,) {final _that = this;
switch (_that) {
case _ReportDto() when $default != null:
return $default(_that.technicianNotes,_that.technicianRecommendation,_that.customerComments,_that.travelMinutes,_that.workMinutes,_that.breakMinutes,_that.subJobId,_that.subJobOptions,_that.subJobRequired,_that.workLocation,_that.workLocationSuggestion,_that.workLatitude,_that.workLongitude,_that.fields);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ReportDto implements ReportDto {
  const _ReportDto({@JsonKey(fromJson: asString) this.technicianNotes, @JsonKey(fromJson: asString) this.technicianRecommendation, @JsonKey(fromJson: asString) this.customerComments, @JsonKey(fromJson: asInt) this.travelMinutes, @JsonKey(fromJson: asInt) this.workMinutes, @JsonKey(fromJson: asInt) this.breakMinutes, @JsonKey(fromJson: _optionalId) this.subJobId, @JsonKey(includeToJson: false) this.subJobOptions, @JsonKey(fromJson: _boolFalse) this.subJobRequired = false, @JsonKey(fromJson: asString) this.workLocation, @JsonKey(fromJson: asString) this.workLocationSuggestion, @JsonKey(fromJson: asDouble) this.workLatitude, @JsonKey(fromJson: asDouble) this.workLongitude, @JsonKey(fromJson: _rawList) final  List<Map<String, dynamic>> fields = const []}): _fields = fields;
  factory _ReportDto.fromJson(Map<String, dynamic> json) => _$ReportDtoFromJson(json);

@override@JsonKey(fromJson: asString) final  String? technicianNotes;
@override@JsonKey(fromJson: asString) final  String? technicianRecommendation;
@override@JsonKey(fromJson: asString) final  String? customerComments;
@override@JsonKey(fromJson: asInt) final  int? travelMinutes;
@override@JsonKey(fromJson: asInt) final  int? workMinutes;
@override@JsonKey(fromJson: asInt) final  int? breakMinutes;
@override@JsonKey(fromJson: _optionalId) final  String? subJobId;
@override@JsonKey(includeToJson: false) final  Object? subJobOptions;
@override@JsonKey(fromJson: _boolFalse) final  bool subJobRequired;
@override@JsonKey(fromJson: asString) final  String? workLocation;
@override@JsonKey(fromJson: asString) final  String? workLocationSuggestion;
@override@JsonKey(fromJson: asDouble) final  double? workLatitude;
@override@JsonKey(fromJson: asDouble) final  double? workLongitude;
/// The job type's report template: `[{id, label, key, type, options, required, answer}]`.
 final  List<Map<String, dynamic>> _fields;
/// The job type's report template: `[{id, label, key, type, options, required, answer}]`.
@override@JsonKey(fromJson: _rawList) List<Map<String, dynamic>> get fields {
  if (_fields is EqualUnmodifiableListView) return _fields;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_fields);
}


/// Create a copy of ReportDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReportDtoCopyWith<_ReportDto> get copyWith => __$ReportDtoCopyWithImpl<_ReportDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ReportDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReportDto&&(identical(other.technicianNotes, technicianNotes) || other.technicianNotes == technicianNotes)&&(identical(other.technicianRecommendation, technicianRecommendation) || other.technicianRecommendation == technicianRecommendation)&&(identical(other.customerComments, customerComments) || other.customerComments == customerComments)&&(identical(other.travelMinutes, travelMinutes) || other.travelMinutes == travelMinutes)&&(identical(other.workMinutes, workMinutes) || other.workMinutes == workMinutes)&&(identical(other.breakMinutes, breakMinutes) || other.breakMinutes == breakMinutes)&&(identical(other.subJobId, subJobId) || other.subJobId == subJobId)&&const DeepCollectionEquality().equals(other.subJobOptions, subJobOptions)&&(identical(other.subJobRequired, subJobRequired) || other.subJobRequired == subJobRequired)&&(identical(other.workLocation, workLocation) || other.workLocation == workLocation)&&(identical(other.workLocationSuggestion, workLocationSuggestion) || other.workLocationSuggestion == workLocationSuggestion)&&(identical(other.workLatitude, workLatitude) || other.workLatitude == workLatitude)&&(identical(other.workLongitude, workLongitude) || other.workLongitude == workLongitude)&&const DeepCollectionEquality().equals(other._fields, _fields));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,technicianNotes,technicianRecommendation,customerComments,travelMinutes,workMinutes,breakMinutes,subJobId,const DeepCollectionEquality().hash(subJobOptions),subJobRequired,workLocation,workLocationSuggestion,workLatitude,workLongitude,const DeepCollectionEquality().hash(_fields));

@override
String toString() {
  return 'ReportDto(technicianNotes: $technicianNotes, technicianRecommendation: $technicianRecommendation, customerComments: $customerComments, travelMinutes: $travelMinutes, workMinutes: $workMinutes, breakMinutes: $breakMinutes, subJobId: $subJobId, subJobOptions: $subJobOptions, subJobRequired: $subJobRequired, workLocation: $workLocation, workLocationSuggestion: $workLocationSuggestion, workLatitude: $workLatitude, workLongitude: $workLongitude, fields: $fields)';
}


}

/// @nodoc
abstract mixin class _$ReportDtoCopyWith<$Res> implements $ReportDtoCopyWith<$Res> {
  factory _$ReportDtoCopyWith(_ReportDto value, $Res Function(_ReportDto) _then) = __$ReportDtoCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(fromJson: asString) String? technicianNotes,@JsonKey(fromJson: asString) String? technicianRecommendation,@JsonKey(fromJson: asString) String? customerComments,@JsonKey(fromJson: asInt) int? travelMinutes,@JsonKey(fromJson: asInt) int? workMinutes,@JsonKey(fromJson: asInt) int? breakMinutes,@JsonKey(fromJson: _optionalId) String? subJobId,@JsonKey(includeToJson: false) Object? subJobOptions,@JsonKey(fromJson: _boolFalse) bool subJobRequired,@JsonKey(fromJson: asString) String? workLocation,@JsonKey(fromJson: asString) String? workLocationSuggestion,@JsonKey(fromJson: asDouble) double? workLatitude,@JsonKey(fromJson: asDouble) double? workLongitude,@JsonKey(fromJson: _rawList) List<Map<String, dynamic>> fields
});




}
/// @nodoc
class __$ReportDtoCopyWithImpl<$Res>
    implements _$ReportDtoCopyWith<$Res> {
  __$ReportDtoCopyWithImpl(this._self, this._then);

  final _ReportDto _self;
  final $Res Function(_ReportDto) _then;

/// Create a copy of ReportDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? technicianNotes = freezed,Object? technicianRecommendation = freezed,Object? customerComments = freezed,Object? travelMinutes = freezed,Object? workMinutes = freezed,Object? breakMinutes = freezed,Object? subJobId = freezed,Object? subJobOptions = freezed,Object? subJobRequired = null,Object? workLocation = freezed,Object? workLocationSuggestion = freezed,Object? workLatitude = freezed,Object? workLongitude = freezed,Object? fields = null,}) {
  return _then(_ReportDto(
technicianNotes: freezed == technicianNotes ? _self.technicianNotes : technicianNotes // ignore: cast_nullable_to_non_nullable
as String?,technicianRecommendation: freezed == technicianRecommendation ? _self.technicianRecommendation : technicianRecommendation // ignore: cast_nullable_to_non_nullable
as String?,customerComments: freezed == customerComments ? _self.customerComments : customerComments // ignore: cast_nullable_to_non_nullable
as String?,travelMinutes: freezed == travelMinutes ? _self.travelMinutes : travelMinutes // ignore: cast_nullable_to_non_nullable
as int?,workMinutes: freezed == workMinutes ? _self.workMinutes : workMinutes // ignore: cast_nullable_to_non_nullable
as int?,breakMinutes: freezed == breakMinutes ? _self.breakMinutes : breakMinutes // ignore: cast_nullable_to_non_nullable
as int?,subJobId: freezed == subJobId ? _self.subJobId : subJobId // ignore: cast_nullable_to_non_nullable
as String?,subJobOptions: freezed == subJobOptions ? _self.subJobOptions : subJobOptions ,subJobRequired: null == subJobRequired ? _self.subJobRequired : subJobRequired // ignore: cast_nullable_to_non_nullable
as bool,workLocation: freezed == workLocation ? _self.workLocation : workLocation // ignore: cast_nullable_to_non_nullable
as String?,workLocationSuggestion: freezed == workLocationSuggestion ? _self.workLocationSuggestion : workLocationSuggestion // ignore: cast_nullable_to_non_nullable
as String?,workLatitude: freezed == workLatitude ? _self.workLatitude : workLatitude // ignore: cast_nullable_to_non_nullable
as double?,workLongitude: freezed == workLongitude ? _self.workLongitude : workLongitude // ignore: cast_nullable_to_non_nullable
as double?,fields: null == fields ? _self._fields : fields // ignore: cast_nullable_to_non_nullable
as List<Map<String, dynamic>>,
  ));
}


}


/// @nodoc
mixin _$TimelineEntryDto {

/// Raw server status (new, scheduled, dispatched, in_progress, ...).
@JsonKey(fromJson: asString) String? get status;@JsonKey(fromJson: asString) String? get label;@JsonKey(fromJson: asDateTime) DateTime? get at;@JsonKey(fromJson: asString) String? get by;@JsonKey(fromJson: asString) String? get note;
/// Create a copy of TimelineEntryDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TimelineEntryDtoCopyWith<TimelineEntryDto> get copyWith => _$TimelineEntryDtoCopyWithImpl<TimelineEntryDto>(this as TimelineEntryDto, _$identity);

  /// Serializes this TimelineEntryDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TimelineEntryDto&&(identical(other.status, status) || other.status == status)&&(identical(other.label, label) || other.label == label)&&(identical(other.at, at) || other.at == at)&&(identical(other.by, by) || other.by == by)&&(identical(other.note, note) || other.note == note));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,status,label,at,by,note);

@override
String toString() {
  return 'TimelineEntryDto(status: $status, label: $label, at: $at, by: $by, note: $note)';
}


}

/// @nodoc
abstract mixin class $TimelineEntryDtoCopyWith<$Res>  {
  factory $TimelineEntryDtoCopyWith(TimelineEntryDto value, $Res Function(TimelineEntryDto) _then) = _$TimelineEntryDtoCopyWithImpl;
@useResult
$Res call({
@JsonKey(fromJson: asString) String? status,@JsonKey(fromJson: asString) String? label,@JsonKey(fromJson: asDateTime) DateTime? at,@JsonKey(fromJson: asString) String? by,@JsonKey(fromJson: asString) String? note
});




}
/// @nodoc
class _$TimelineEntryDtoCopyWithImpl<$Res>
    implements $TimelineEntryDtoCopyWith<$Res> {
  _$TimelineEntryDtoCopyWithImpl(this._self, this._then);

  final TimelineEntryDto _self;
  final $Res Function(TimelineEntryDto) _then;

/// Create a copy of TimelineEntryDto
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


/// Adds pattern-matching-related methods to [TimelineEntryDto].
extension TimelineEntryDtoPatterns on TimelineEntryDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TimelineEntryDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TimelineEntryDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TimelineEntryDto value)  $default,){
final _that = this;
switch (_that) {
case _TimelineEntryDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TimelineEntryDto value)?  $default,){
final _that = this;
switch (_that) {
case _TimelineEntryDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(fromJson: asString)  String? status, @JsonKey(fromJson: asString)  String? label, @JsonKey(fromJson: asDateTime)  DateTime? at, @JsonKey(fromJson: asString)  String? by, @JsonKey(fromJson: asString)  String? note)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TimelineEntryDto() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(fromJson: asString)  String? status, @JsonKey(fromJson: asString)  String? label, @JsonKey(fromJson: asDateTime)  DateTime? at, @JsonKey(fromJson: asString)  String? by, @JsonKey(fromJson: asString)  String? note)  $default,) {final _that = this;
switch (_that) {
case _TimelineEntryDto():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(fromJson: asString)  String? status, @JsonKey(fromJson: asString)  String? label, @JsonKey(fromJson: asDateTime)  DateTime? at, @JsonKey(fromJson: asString)  String? by, @JsonKey(fromJson: asString)  String? note)?  $default,) {final _that = this;
switch (_that) {
case _TimelineEntryDto() when $default != null:
return $default(_that.status,_that.label,_that.at,_that.by,_that.note);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TimelineEntryDto implements TimelineEntryDto {
  const _TimelineEntryDto({@JsonKey(fromJson: asString) this.status, @JsonKey(fromJson: asString) this.label, @JsonKey(fromJson: asDateTime) this.at, @JsonKey(fromJson: asString) this.by, @JsonKey(fromJson: asString) this.note});
  factory _TimelineEntryDto.fromJson(Map<String, dynamic> json) => _$TimelineEntryDtoFromJson(json);

/// Raw server status (new, scheduled, dispatched, in_progress, ...).
@override@JsonKey(fromJson: asString) final  String? status;
@override@JsonKey(fromJson: asString) final  String? label;
@override@JsonKey(fromJson: asDateTime) final  DateTime? at;
@override@JsonKey(fromJson: asString) final  String? by;
@override@JsonKey(fromJson: asString) final  String? note;

/// Create a copy of TimelineEntryDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TimelineEntryDtoCopyWith<_TimelineEntryDto> get copyWith => __$TimelineEntryDtoCopyWithImpl<_TimelineEntryDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TimelineEntryDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _TimelineEntryDto&&(identical(other.status, status) || other.status == status)&&(identical(other.label, label) || other.label == label)&&(identical(other.at, at) || other.at == at)&&(identical(other.by, by) || other.by == by)&&(identical(other.note, note) || other.note == note));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,status,label,at,by,note);

@override
String toString() {
  return 'TimelineEntryDto(status: $status, label: $label, at: $at, by: $by, note: $note)';
}


}

/// @nodoc
abstract mixin class _$TimelineEntryDtoCopyWith<$Res> implements $TimelineEntryDtoCopyWith<$Res> {
  factory _$TimelineEntryDtoCopyWith(_TimelineEntryDto value, $Res Function(_TimelineEntryDto) _then) = __$TimelineEntryDtoCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(fromJson: asString) String? status,@JsonKey(fromJson: asString) String? label,@JsonKey(fromJson: asDateTime) DateTime? at,@JsonKey(fromJson: asString) String? by,@JsonKey(fromJson: asString) String? note
});




}
/// @nodoc
class __$TimelineEntryDtoCopyWithImpl<$Res>
    implements _$TimelineEntryDtoCopyWith<$Res> {
  __$TimelineEntryDtoCopyWithImpl(this._self, this._then);

  final _TimelineEntryDto _self;
  final $Res Function(_TimelineEntryDto) _then;

/// Create a copy of TimelineEntryDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = freezed,Object? label = freezed,Object? at = freezed,Object? by = freezed,Object? note = freezed,}) {
  return _then(_TimelineEntryDto(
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
mixin _$JobActionsDto {

@JsonKey(fromJson: _boolFalse) bool get canStart;@JsonKey(fromJson: _boolFalse) bool get canPause;@JsonKey(fromJson: _boolFalse) bool get canResume;@JsonKey(fromJson: _boolFalse) bool get canSaveReport;@JsonKey(fromJson: _boolFalse) bool get canAddParts;@JsonKey(fromJson: _boolFalse) bool get canAddPhotos;@JsonKey(fromJson: _boolFalse) bool get canComplete;@JsonKey(fromJson: _boolFalse) bool get signatureRequired;@JsonKey(includeToJson: false) Object? get missingToComplete;
/// Create a copy of JobActionsDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$JobActionsDtoCopyWith<JobActionsDto> get copyWith => _$JobActionsDtoCopyWithImpl<JobActionsDto>(this as JobActionsDto, _$identity);

  /// Serializes this JobActionsDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is JobActionsDto&&(identical(other.canStart, canStart) || other.canStart == canStart)&&(identical(other.canPause, canPause) || other.canPause == canPause)&&(identical(other.canResume, canResume) || other.canResume == canResume)&&(identical(other.canSaveReport, canSaveReport) || other.canSaveReport == canSaveReport)&&(identical(other.canAddParts, canAddParts) || other.canAddParts == canAddParts)&&(identical(other.canAddPhotos, canAddPhotos) || other.canAddPhotos == canAddPhotos)&&(identical(other.canComplete, canComplete) || other.canComplete == canComplete)&&(identical(other.signatureRequired, signatureRequired) || other.signatureRequired == signatureRequired)&&const DeepCollectionEquality().equals(other.missingToComplete, missingToComplete));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,canStart,canPause,canResume,canSaveReport,canAddParts,canAddPhotos,canComplete,signatureRequired,const DeepCollectionEquality().hash(missingToComplete));

@override
String toString() {
  return 'JobActionsDto(canStart: $canStart, canPause: $canPause, canResume: $canResume, canSaveReport: $canSaveReport, canAddParts: $canAddParts, canAddPhotos: $canAddPhotos, canComplete: $canComplete, signatureRequired: $signatureRequired, missingToComplete: $missingToComplete)';
}


}

/// @nodoc
abstract mixin class $JobActionsDtoCopyWith<$Res>  {
  factory $JobActionsDtoCopyWith(JobActionsDto value, $Res Function(JobActionsDto) _then) = _$JobActionsDtoCopyWithImpl;
@useResult
$Res call({
@JsonKey(fromJson: _boolFalse) bool canStart,@JsonKey(fromJson: _boolFalse) bool canPause,@JsonKey(fromJson: _boolFalse) bool canResume,@JsonKey(fromJson: _boolFalse) bool canSaveReport,@JsonKey(fromJson: _boolFalse) bool canAddParts,@JsonKey(fromJson: _boolFalse) bool canAddPhotos,@JsonKey(fromJson: _boolFalse) bool canComplete,@JsonKey(fromJson: _boolFalse) bool signatureRequired,@JsonKey(includeToJson: false) Object? missingToComplete
});




}
/// @nodoc
class _$JobActionsDtoCopyWithImpl<$Res>
    implements $JobActionsDtoCopyWith<$Res> {
  _$JobActionsDtoCopyWithImpl(this._self, this._then);

  final JobActionsDto _self;
  final $Res Function(JobActionsDto) _then;

/// Create a copy of JobActionsDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? canStart = null,Object? canPause = null,Object? canResume = null,Object? canSaveReport = null,Object? canAddParts = null,Object? canAddPhotos = null,Object? canComplete = null,Object? signatureRequired = null,Object? missingToComplete = freezed,}) {
  return _then(_self.copyWith(
canStart: null == canStart ? _self.canStart : canStart // ignore: cast_nullable_to_non_nullable
as bool,canPause: null == canPause ? _self.canPause : canPause // ignore: cast_nullable_to_non_nullable
as bool,canResume: null == canResume ? _self.canResume : canResume // ignore: cast_nullable_to_non_nullable
as bool,canSaveReport: null == canSaveReport ? _self.canSaveReport : canSaveReport // ignore: cast_nullable_to_non_nullable
as bool,canAddParts: null == canAddParts ? _self.canAddParts : canAddParts // ignore: cast_nullable_to_non_nullable
as bool,canAddPhotos: null == canAddPhotos ? _self.canAddPhotos : canAddPhotos // ignore: cast_nullable_to_non_nullable
as bool,canComplete: null == canComplete ? _self.canComplete : canComplete // ignore: cast_nullable_to_non_nullable
as bool,signatureRequired: null == signatureRequired ? _self.signatureRequired : signatureRequired // ignore: cast_nullable_to_non_nullable
as bool,missingToComplete: freezed == missingToComplete ? _self.missingToComplete : missingToComplete ,
  ));
}

}


/// Adds pattern-matching-related methods to [JobActionsDto].
extension JobActionsDtoPatterns on JobActionsDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _JobActionsDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _JobActionsDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _JobActionsDto value)  $default,){
final _that = this;
switch (_that) {
case _JobActionsDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _JobActionsDto value)?  $default,){
final _that = this;
switch (_that) {
case _JobActionsDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(fromJson: _boolFalse)  bool canStart, @JsonKey(fromJson: _boolFalse)  bool canPause, @JsonKey(fromJson: _boolFalse)  bool canResume, @JsonKey(fromJson: _boolFalse)  bool canSaveReport, @JsonKey(fromJson: _boolFalse)  bool canAddParts, @JsonKey(fromJson: _boolFalse)  bool canAddPhotos, @JsonKey(fromJson: _boolFalse)  bool canComplete, @JsonKey(fromJson: _boolFalse)  bool signatureRequired, @JsonKey(includeToJson: false)  Object? missingToComplete)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _JobActionsDto() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(fromJson: _boolFalse)  bool canStart, @JsonKey(fromJson: _boolFalse)  bool canPause, @JsonKey(fromJson: _boolFalse)  bool canResume, @JsonKey(fromJson: _boolFalse)  bool canSaveReport, @JsonKey(fromJson: _boolFalse)  bool canAddParts, @JsonKey(fromJson: _boolFalse)  bool canAddPhotos, @JsonKey(fromJson: _boolFalse)  bool canComplete, @JsonKey(fromJson: _boolFalse)  bool signatureRequired, @JsonKey(includeToJson: false)  Object? missingToComplete)  $default,) {final _that = this;
switch (_that) {
case _JobActionsDto():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(fromJson: _boolFalse)  bool canStart, @JsonKey(fromJson: _boolFalse)  bool canPause, @JsonKey(fromJson: _boolFalse)  bool canResume, @JsonKey(fromJson: _boolFalse)  bool canSaveReport, @JsonKey(fromJson: _boolFalse)  bool canAddParts, @JsonKey(fromJson: _boolFalse)  bool canAddPhotos, @JsonKey(fromJson: _boolFalse)  bool canComplete, @JsonKey(fromJson: _boolFalse)  bool signatureRequired, @JsonKey(includeToJson: false)  Object? missingToComplete)?  $default,) {final _that = this;
switch (_that) {
case _JobActionsDto() when $default != null:
return $default(_that.canStart,_that.canPause,_that.canResume,_that.canSaveReport,_that.canAddParts,_that.canAddPhotos,_that.canComplete,_that.signatureRequired,_that.missingToComplete);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _JobActionsDto implements JobActionsDto {
  const _JobActionsDto({@JsonKey(fromJson: _boolFalse) this.canStart = false, @JsonKey(fromJson: _boolFalse) this.canPause = false, @JsonKey(fromJson: _boolFalse) this.canResume = false, @JsonKey(fromJson: _boolFalse) this.canSaveReport = false, @JsonKey(fromJson: _boolFalse) this.canAddParts = false, @JsonKey(fromJson: _boolFalse) this.canAddPhotos = false, @JsonKey(fromJson: _boolFalse) this.canComplete = false, @JsonKey(fromJson: _boolFalse) this.signatureRequired = false, @JsonKey(includeToJson: false) this.missingToComplete});
  factory _JobActionsDto.fromJson(Map<String, dynamic> json) => _$JobActionsDtoFromJson(json);

@override@JsonKey(fromJson: _boolFalse) final  bool canStart;
@override@JsonKey(fromJson: _boolFalse) final  bool canPause;
@override@JsonKey(fromJson: _boolFalse) final  bool canResume;
@override@JsonKey(fromJson: _boolFalse) final  bool canSaveReport;
@override@JsonKey(fromJson: _boolFalse) final  bool canAddParts;
@override@JsonKey(fromJson: _boolFalse) final  bool canAddPhotos;
@override@JsonKey(fromJson: _boolFalse) final  bool canComplete;
@override@JsonKey(fromJson: _boolFalse) final  bool signatureRequired;
@override@JsonKey(includeToJson: false) final  Object? missingToComplete;

/// Create a copy of JobActionsDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$JobActionsDtoCopyWith<_JobActionsDto> get copyWith => __$JobActionsDtoCopyWithImpl<_JobActionsDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$JobActionsDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _JobActionsDto&&(identical(other.canStart, canStart) || other.canStart == canStart)&&(identical(other.canPause, canPause) || other.canPause == canPause)&&(identical(other.canResume, canResume) || other.canResume == canResume)&&(identical(other.canSaveReport, canSaveReport) || other.canSaveReport == canSaveReport)&&(identical(other.canAddParts, canAddParts) || other.canAddParts == canAddParts)&&(identical(other.canAddPhotos, canAddPhotos) || other.canAddPhotos == canAddPhotos)&&(identical(other.canComplete, canComplete) || other.canComplete == canComplete)&&(identical(other.signatureRequired, signatureRequired) || other.signatureRequired == signatureRequired)&&const DeepCollectionEquality().equals(other.missingToComplete, missingToComplete));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,canStart,canPause,canResume,canSaveReport,canAddParts,canAddPhotos,canComplete,signatureRequired,const DeepCollectionEquality().hash(missingToComplete));

@override
String toString() {
  return 'JobActionsDto(canStart: $canStart, canPause: $canPause, canResume: $canResume, canSaveReport: $canSaveReport, canAddParts: $canAddParts, canAddPhotos: $canAddPhotos, canComplete: $canComplete, signatureRequired: $signatureRequired, missingToComplete: $missingToComplete)';
}


}

/// @nodoc
abstract mixin class _$JobActionsDtoCopyWith<$Res> implements $JobActionsDtoCopyWith<$Res> {
  factory _$JobActionsDtoCopyWith(_JobActionsDto value, $Res Function(_JobActionsDto) _then) = __$JobActionsDtoCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(fromJson: _boolFalse) bool canStart,@JsonKey(fromJson: _boolFalse) bool canPause,@JsonKey(fromJson: _boolFalse) bool canResume,@JsonKey(fromJson: _boolFalse) bool canSaveReport,@JsonKey(fromJson: _boolFalse) bool canAddParts,@JsonKey(fromJson: _boolFalse) bool canAddPhotos,@JsonKey(fromJson: _boolFalse) bool canComplete,@JsonKey(fromJson: _boolFalse) bool signatureRequired,@JsonKey(includeToJson: false) Object? missingToComplete
});




}
/// @nodoc
class __$JobActionsDtoCopyWithImpl<$Res>
    implements _$JobActionsDtoCopyWith<$Res> {
  __$JobActionsDtoCopyWithImpl(this._self, this._then);

  final _JobActionsDto _self;
  final $Res Function(_JobActionsDto) _then;

/// Create a copy of JobActionsDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? canStart = null,Object? canPause = null,Object? canResume = null,Object? canSaveReport = null,Object? canAddParts = null,Object? canAddPhotos = null,Object? canComplete = null,Object? signatureRequired = null,Object? missingToComplete = freezed,}) {
  return _then(_JobActionsDto(
canStart: null == canStart ? _self.canStart : canStart // ignore: cast_nullable_to_non_nullable
as bool,canPause: null == canPause ? _self.canPause : canPause // ignore: cast_nullable_to_non_nullable
as bool,canResume: null == canResume ? _self.canResume : canResume // ignore: cast_nullable_to_non_nullable
as bool,canSaveReport: null == canSaveReport ? _self.canSaveReport : canSaveReport // ignore: cast_nullable_to_non_nullable
as bool,canAddParts: null == canAddParts ? _self.canAddParts : canAddParts // ignore: cast_nullable_to_non_nullable
as bool,canAddPhotos: null == canAddPhotos ? _self.canAddPhotos : canAddPhotos // ignore: cast_nullable_to_non_nullable
as bool,canComplete: null == canComplete ? _self.canComplete : canComplete // ignore: cast_nullable_to_non_nullable
as bool,signatureRequired: null == signatureRequired ? _self.signatureRequired : signatureRequired // ignore: cast_nullable_to_non_nullable
as bool,missingToComplete: freezed == missingToComplete ? _self.missingToComplete : missingToComplete ,
  ));
}


}

// dart format on
