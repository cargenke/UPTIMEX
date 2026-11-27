// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'job_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$JobDto {

@JsonKey(fromJson: asId) String get id;@JsonKey(fromJson: asString) String? get jobNumber;@JsonKey(fromJson: JobStatus.fromApi) JobStatus get status;@JsonKey(fromJson: asString) String? get statusLabel;@JsonKey(fromJson: JobPriority.fromApi) JobPriority get priority;@JsonKey(fromJson: asString) String? get type;@JsonKey(fromJson: asString) String? get customer;@JsonKey(fromJson: asString) String? get site;@JsonKey(fromJson: asString) String? get equipment;@JsonKey(fromJson: asString) String? get serialNumber;@JsonKey(fromJson: asDateTime) DateTime? get scheduledDate;@JsonKey(fromJson: asString) String? get scheduledTime;@JsonKey(fromJson: asString) String? get problem;@JsonKey(fromJson: asDateTime) DateTime? get updatedAt;
/// Create a copy of JobDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$JobDtoCopyWith<JobDto> get copyWith => _$JobDtoCopyWithImpl<JobDto>(this as JobDto, _$identity);

  /// Serializes this JobDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is JobDto&&(identical(other.id, id) || other.id == id)&&(identical(other.jobNumber, jobNumber) || other.jobNumber == jobNumber)&&(identical(other.status, status) || other.status == status)&&(identical(other.statusLabel, statusLabel) || other.statusLabel == statusLabel)&&(identical(other.priority, priority) || other.priority == priority)&&(identical(other.type, type) || other.type == type)&&(identical(other.customer, customer) || other.customer == customer)&&(identical(other.site, site) || other.site == site)&&(identical(other.equipment, equipment) || other.equipment == equipment)&&(identical(other.serialNumber, serialNumber) || other.serialNumber == serialNumber)&&(identical(other.scheduledDate, scheduledDate) || other.scheduledDate == scheduledDate)&&(identical(other.scheduledTime, scheduledTime) || other.scheduledTime == scheduledTime)&&(identical(other.problem, problem) || other.problem == problem)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,jobNumber,status,statusLabel,priority,type,customer,site,equipment,serialNumber,scheduledDate,scheduledTime,problem,updatedAt);

@override
String toString() {
  return 'JobDto(id: $id, jobNumber: $jobNumber, status: $status, statusLabel: $statusLabel, priority: $priority, type: $type, customer: $customer, site: $site, equipment: $equipment, serialNumber: $serialNumber, scheduledDate: $scheduledDate, scheduledTime: $scheduledTime, problem: $problem, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class $JobDtoCopyWith<$Res>  {
  factory $JobDtoCopyWith(JobDto value, $Res Function(JobDto) _then) = _$JobDtoCopyWithImpl;
@useResult
$Res call({
@JsonKey(fromJson: asId) String id,@JsonKey(fromJson: asString) String? jobNumber,@JsonKey(fromJson: JobStatus.fromApi) JobStatus status,@JsonKey(fromJson: asString) String? statusLabel,@JsonKey(fromJson: JobPriority.fromApi) JobPriority priority,@JsonKey(fromJson: asString) String? type,@JsonKey(fromJson: asString) String? customer,@JsonKey(fromJson: asString) String? site,@JsonKey(fromJson: asString) String? equipment,@JsonKey(fromJson: asString) String? serialNumber,@JsonKey(fromJson: asDateTime) DateTime? scheduledDate,@JsonKey(fromJson: asString) String? scheduledTime,@JsonKey(fromJson: asString) String? problem,@JsonKey(fromJson: asDateTime) DateTime? updatedAt
});




}
/// @nodoc
class _$JobDtoCopyWithImpl<$Res>
    implements $JobDtoCopyWith<$Res> {
  _$JobDtoCopyWithImpl(this._self, this._then);

  final JobDto _self;
  final $Res Function(JobDto) _then;

/// Create a copy of JobDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? jobNumber = freezed,Object? status = null,Object? statusLabel = freezed,Object? priority = null,Object? type = freezed,Object? customer = freezed,Object? site = freezed,Object? equipment = freezed,Object? serialNumber = freezed,Object? scheduledDate = freezed,Object? scheduledTime = freezed,Object? problem = freezed,Object? updatedAt = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,jobNumber: freezed == jobNumber ? _self.jobNumber : jobNumber // ignore: cast_nullable_to_non_nullable
as String?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as JobStatus,statusLabel: freezed == statusLabel ? _self.statusLabel : statusLabel // ignore: cast_nullable_to_non_nullable
as String?,priority: null == priority ? _self.priority : priority // ignore: cast_nullable_to_non_nullable
as JobPriority,type: freezed == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String?,customer: freezed == customer ? _self.customer : customer // ignore: cast_nullable_to_non_nullable
as String?,site: freezed == site ? _self.site : site // ignore: cast_nullable_to_non_nullable
as String?,equipment: freezed == equipment ? _self.equipment : equipment // ignore: cast_nullable_to_non_nullable
as String?,serialNumber: freezed == serialNumber ? _self.serialNumber : serialNumber // ignore: cast_nullable_to_non_nullable
as String?,scheduledDate: freezed == scheduledDate ? _self.scheduledDate : scheduledDate // ignore: cast_nullable_to_non_nullable
as DateTime?,scheduledTime: freezed == scheduledTime ? _self.scheduledTime : scheduledTime // ignore: cast_nullable_to_non_nullable
as String?,problem: freezed == problem ? _self.problem : problem // ignore: cast_nullable_to_non_nullable
as String?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [JobDto].
extension JobDtoPatterns on JobDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _JobDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _JobDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _JobDto value)  $default,){
final _that = this;
switch (_that) {
case _JobDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _JobDto value)?  $default,){
final _that = this;
switch (_that) {
case _JobDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(fromJson: asId)  String id, @JsonKey(fromJson: asString)  String? jobNumber, @JsonKey(fromJson: JobStatus.fromApi)  JobStatus status, @JsonKey(fromJson: asString)  String? statusLabel, @JsonKey(fromJson: JobPriority.fromApi)  JobPriority priority, @JsonKey(fromJson: asString)  String? type, @JsonKey(fromJson: asString)  String? customer, @JsonKey(fromJson: asString)  String? site, @JsonKey(fromJson: asString)  String? equipment, @JsonKey(fromJson: asString)  String? serialNumber, @JsonKey(fromJson: asDateTime)  DateTime? scheduledDate, @JsonKey(fromJson: asString)  String? scheduledTime, @JsonKey(fromJson: asString)  String? problem, @JsonKey(fromJson: asDateTime)  DateTime? updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _JobDto() when $default != null:
return $default(_that.id,_that.jobNumber,_that.status,_that.statusLabel,_that.priority,_that.type,_that.customer,_that.site,_that.equipment,_that.serialNumber,_that.scheduledDate,_that.scheduledTime,_that.problem,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(fromJson: asId)  String id, @JsonKey(fromJson: asString)  String? jobNumber, @JsonKey(fromJson: JobStatus.fromApi)  JobStatus status, @JsonKey(fromJson: asString)  String? statusLabel, @JsonKey(fromJson: JobPriority.fromApi)  JobPriority priority, @JsonKey(fromJson: asString)  String? type, @JsonKey(fromJson: asString)  String? customer, @JsonKey(fromJson: asString)  String? site, @JsonKey(fromJson: asString)  String? equipment, @JsonKey(fromJson: asString)  String? serialNumber, @JsonKey(fromJson: asDateTime)  DateTime? scheduledDate, @JsonKey(fromJson: asString)  String? scheduledTime, @JsonKey(fromJson: asString)  String? problem, @JsonKey(fromJson: asDateTime)  DateTime? updatedAt)  $default,) {final _that = this;
switch (_that) {
case _JobDto():
return $default(_that.id,_that.jobNumber,_that.status,_that.statusLabel,_that.priority,_that.type,_that.customer,_that.site,_that.equipment,_that.serialNumber,_that.scheduledDate,_that.scheduledTime,_that.problem,_that.updatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(fromJson: asId)  String id, @JsonKey(fromJson: asString)  String? jobNumber, @JsonKey(fromJson: JobStatus.fromApi)  JobStatus status, @JsonKey(fromJson: asString)  String? statusLabel, @JsonKey(fromJson: JobPriority.fromApi)  JobPriority priority, @JsonKey(fromJson: asString)  String? type, @JsonKey(fromJson: asString)  String? customer, @JsonKey(fromJson: asString)  String? site, @JsonKey(fromJson: asString)  String? equipment, @JsonKey(fromJson: asString)  String? serialNumber, @JsonKey(fromJson: asDateTime)  DateTime? scheduledDate, @JsonKey(fromJson: asString)  String? scheduledTime, @JsonKey(fromJson: asString)  String? problem, @JsonKey(fromJson: asDateTime)  DateTime? updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _JobDto() when $default != null:
return $default(_that.id,_that.jobNumber,_that.status,_that.statusLabel,_that.priority,_that.type,_that.customer,_that.site,_that.equipment,_that.serialNumber,_that.scheduledDate,_that.scheduledTime,_that.problem,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _JobDto extends JobDto {
  const _JobDto({@JsonKey(fromJson: asId) this.id = '', @JsonKey(fromJson: asString) this.jobNumber, @JsonKey(fromJson: JobStatus.fromApi) this.status = JobStatus.unknown, @JsonKey(fromJson: asString) this.statusLabel, @JsonKey(fromJson: JobPriority.fromApi) this.priority = JobPriority.normal, @JsonKey(fromJson: asString) this.type, @JsonKey(fromJson: asString) this.customer, @JsonKey(fromJson: asString) this.site, @JsonKey(fromJson: asString) this.equipment, @JsonKey(fromJson: asString) this.serialNumber, @JsonKey(fromJson: asDateTime) this.scheduledDate, @JsonKey(fromJson: asString) this.scheduledTime, @JsonKey(fromJson: asString) this.problem, @JsonKey(fromJson: asDateTime) this.updatedAt}): super._();
  factory _JobDto.fromJson(Map<String, dynamic> json) => _$JobDtoFromJson(json);

@override@JsonKey(fromJson: asId) final  String id;
@override@JsonKey(fromJson: asString) final  String? jobNumber;
@override@JsonKey(fromJson: JobStatus.fromApi) final  JobStatus status;
@override@JsonKey(fromJson: asString) final  String? statusLabel;
@override@JsonKey(fromJson: JobPriority.fromApi) final  JobPriority priority;
@override@JsonKey(fromJson: asString) final  String? type;
@override@JsonKey(fromJson: asString) final  String? customer;
@override@JsonKey(fromJson: asString) final  String? site;
@override@JsonKey(fromJson: asString) final  String? equipment;
@override@JsonKey(fromJson: asString) final  String? serialNumber;
@override@JsonKey(fromJson: asDateTime) final  DateTime? scheduledDate;
@override@JsonKey(fromJson: asString) final  String? scheduledTime;
@override@JsonKey(fromJson: asString) final  String? problem;
@override@JsonKey(fromJson: asDateTime) final  DateTime? updatedAt;

/// Create a copy of JobDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$JobDtoCopyWith<_JobDto> get copyWith => __$JobDtoCopyWithImpl<_JobDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$JobDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _JobDto&&(identical(other.id, id) || other.id == id)&&(identical(other.jobNumber, jobNumber) || other.jobNumber == jobNumber)&&(identical(other.status, status) || other.status == status)&&(identical(other.statusLabel, statusLabel) || other.statusLabel == statusLabel)&&(identical(other.priority, priority) || other.priority == priority)&&(identical(other.type, type) || other.type == type)&&(identical(other.customer, customer) || other.customer == customer)&&(identical(other.site, site) || other.site == site)&&(identical(other.equipment, equipment) || other.equipment == equipment)&&(identical(other.serialNumber, serialNumber) || other.serialNumber == serialNumber)&&(identical(other.scheduledDate, scheduledDate) || other.scheduledDate == scheduledDate)&&(identical(other.scheduledTime, scheduledTime) || other.scheduledTime == scheduledTime)&&(identical(other.problem, problem) || other.problem == problem)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,jobNumber,status,statusLabel,priority,type,customer,site,equipment,serialNumber,scheduledDate,scheduledTime,problem,updatedAt);

@override
String toString() {
  return 'JobDto(id: $id, jobNumber: $jobNumber, status: $status, statusLabel: $statusLabel, priority: $priority, type: $type, customer: $customer, site: $site, equipment: $equipment, serialNumber: $serialNumber, scheduledDate: $scheduledDate, scheduledTime: $scheduledTime, problem: $problem, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$JobDtoCopyWith<$Res> implements $JobDtoCopyWith<$Res> {
  factory _$JobDtoCopyWith(_JobDto value, $Res Function(_JobDto) _then) = __$JobDtoCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(fromJson: asId) String id,@JsonKey(fromJson: asString) String? jobNumber,@JsonKey(fromJson: JobStatus.fromApi) JobStatus status,@JsonKey(fromJson: asString) String? statusLabel,@JsonKey(fromJson: JobPriority.fromApi) JobPriority priority,@JsonKey(fromJson: asString) String? type,@JsonKey(fromJson: asString) String? customer,@JsonKey(fromJson: asString) String? site,@JsonKey(fromJson: asString) String? equipment,@JsonKey(fromJson: asString) String? serialNumber,@JsonKey(fromJson: asDateTime) DateTime? scheduledDate,@JsonKey(fromJson: asString) String? scheduledTime,@JsonKey(fromJson: asString) String? problem,@JsonKey(fromJson: asDateTime) DateTime? updatedAt
});




}
/// @nodoc
class __$JobDtoCopyWithImpl<$Res>
    implements _$JobDtoCopyWith<$Res> {
  __$JobDtoCopyWithImpl(this._self, this._then);

  final _JobDto _self;
  final $Res Function(_JobDto) _then;

/// Create a copy of JobDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? jobNumber = freezed,Object? status = null,Object? statusLabel = freezed,Object? priority = null,Object? type = freezed,Object? customer = freezed,Object? site = freezed,Object? equipment = freezed,Object? serialNumber = freezed,Object? scheduledDate = freezed,Object? scheduledTime = freezed,Object? problem = freezed,Object? updatedAt = freezed,}) {
  return _then(_JobDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,jobNumber: freezed == jobNumber ? _self.jobNumber : jobNumber // ignore: cast_nullable_to_non_nullable
as String?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as JobStatus,statusLabel: freezed == statusLabel ? _self.statusLabel : statusLabel // ignore: cast_nullable_to_non_nullable
as String?,priority: null == priority ? _self.priority : priority // ignore: cast_nullable_to_non_nullable
as JobPriority,type: freezed == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String?,customer: freezed == customer ? _self.customer : customer // ignore: cast_nullable_to_non_nullable
as String?,site: freezed == site ? _self.site : site // ignore: cast_nullable_to_non_nullable
as String?,equipment: freezed == equipment ? _self.equipment : equipment // ignore: cast_nullable_to_non_nullable
as String?,serialNumber: freezed == serialNumber ? _self.serialNumber : serialNumber // ignore: cast_nullable_to_non_nullable
as String?,scheduledDate: freezed == scheduledDate ? _self.scheduledDate : scheduledDate // ignore: cast_nullable_to_non_nullable
as DateTime?,scheduledTime: freezed == scheduledTime ? _self.scheduledTime : scheduledTime // ignore: cast_nullable_to_non_nullable
as String?,problem: freezed == problem ? _self.problem : problem // ignore: cast_nullable_to_non_nullable
as String?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}


/// @nodoc
mixin _$SummaryDto {

@JsonKey(fromJson: asInt) int? get toDo;@JsonKey(fromJson: asInt) int? get inProgress;@JsonKey(fromJson: asInt) int? get paused;@JsonKey(fromJson: asInt) int? get today;@JsonKey(fromJson: asInt) int? get completedThisMonth;
/// Create a copy of SummaryDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SummaryDtoCopyWith<SummaryDto> get copyWith => _$SummaryDtoCopyWithImpl<SummaryDto>(this as SummaryDto, _$identity);

  /// Serializes this SummaryDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SummaryDto&&(identical(other.toDo, toDo) || other.toDo == toDo)&&(identical(other.inProgress, inProgress) || other.inProgress == inProgress)&&(identical(other.paused, paused) || other.paused == paused)&&(identical(other.today, today) || other.today == today)&&(identical(other.completedThisMonth, completedThisMonth) || other.completedThisMonth == completedThisMonth));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,toDo,inProgress,paused,today,completedThisMonth);

@override
String toString() {
  return 'SummaryDto(toDo: $toDo, inProgress: $inProgress, paused: $paused, today: $today, completedThisMonth: $completedThisMonth)';
}


}

/// @nodoc
abstract mixin class $SummaryDtoCopyWith<$Res>  {
  factory $SummaryDtoCopyWith(SummaryDto value, $Res Function(SummaryDto) _then) = _$SummaryDtoCopyWithImpl;
@useResult
$Res call({
@JsonKey(fromJson: asInt) int? toDo,@JsonKey(fromJson: asInt) int? inProgress,@JsonKey(fromJson: asInt) int? paused,@JsonKey(fromJson: asInt) int? today,@JsonKey(fromJson: asInt) int? completedThisMonth
});




}
/// @nodoc
class _$SummaryDtoCopyWithImpl<$Res>
    implements $SummaryDtoCopyWith<$Res> {
  _$SummaryDtoCopyWithImpl(this._self, this._then);

  final SummaryDto _self;
  final $Res Function(SummaryDto) _then;

/// Create a copy of SummaryDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? toDo = freezed,Object? inProgress = freezed,Object? paused = freezed,Object? today = freezed,Object? completedThisMonth = freezed,}) {
  return _then(_self.copyWith(
toDo: freezed == toDo ? _self.toDo : toDo // ignore: cast_nullable_to_non_nullable
as int?,inProgress: freezed == inProgress ? _self.inProgress : inProgress // ignore: cast_nullable_to_non_nullable
as int?,paused: freezed == paused ? _self.paused : paused // ignore: cast_nullable_to_non_nullable
as int?,today: freezed == today ? _self.today : today // ignore: cast_nullable_to_non_nullable
as int?,completedThisMonth: freezed == completedThisMonth ? _self.completedThisMonth : completedThisMonth // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [SummaryDto].
extension SummaryDtoPatterns on SummaryDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SummaryDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SummaryDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SummaryDto value)  $default,){
final _that = this;
switch (_that) {
case _SummaryDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SummaryDto value)?  $default,){
final _that = this;
switch (_that) {
case _SummaryDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(fromJson: asInt)  int? toDo, @JsonKey(fromJson: asInt)  int? inProgress, @JsonKey(fromJson: asInt)  int? paused, @JsonKey(fromJson: asInt)  int? today, @JsonKey(fromJson: asInt)  int? completedThisMonth)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SummaryDto() when $default != null:
return $default(_that.toDo,_that.inProgress,_that.paused,_that.today,_that.completedThisMonth);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(fromJson: asInt)  int? toDo, @JsonKey(fromJson: asInt)  int? inProgress, @JsonKey(fromJson: asInt)  int? paused, @JsonKey(fromJson: asInt)  int? today, @JsonKey(fromJson: asInt)  int? completedThisMonth)  $default,) {final _that = this;
switch (_that) {
case _SummaryDto():
return $default(_that.toDo,_that.inProgress,_that.paused,_that.today,_that.completedThisMonth);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(fromJson: asInt)  int? toDo, @JsonKey(fromJson: asInt)  int? inProgress, @JsonKey(fromJson: asInt)  int? paused, @JsonKey(fromJson: asInt)  int? today, @JsonKey(fromJson: asInt)  int? completedThisMonth)?  $default,) {final _that = this;
switch (_that) {
case _SummaryDto() when $default != null:
return $default(_that.toDo,_that.inProgress,_that.paused,_that.today,_that.completedThisMonth);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SummaryDto extends SummaryDto {
  const _SummaryDto({@JsonKey(fromJson: asInt) this.toDo, @JsonKey(fromJson: asInt) this.inProgress, @JsonKey(fromJson: asInt) this.paused, @JsonKey(fromJson: asInt) this.today, @JsonKey(fromJson: asInt) this.completedThisMonth}): super._();
  factory _SummaryDto.fromJson(Map<String, dynamic> json) => _$SummaryDtoFromJson(json);

@override@JsonKey(fromJson: asInt) final  int? toDo;
@override@JsonKey(fromJson: asInt) final  int? inProgress;
@override@JsonKey(fromJson: asInt) final  int? paused;
@override@JsonKey(fromJson: asInt) final  int? today;
@override@JsonKey(fromJson: asInt) final  int? completedThisMonth;

/// Create a copy of SummaryDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SummaryDtoCopyWith<_SummaryDto> get copyWith => __$SummaryDtoCopyWithImpl<_SummaryDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SummaryDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SummaryDto&&(identical(other.toDo, toDo) || other.toDo == toDo)&&(identical(other.inProgress, inProgress) || other.inProgress == inProgress)&&(identical(other.paused, paused) || other.paused == paused)&&(identical(other.today, today) || other.today == today)&&(identical(other.completedThisMonth, completedThisMonth) || other.completedThisMonth == completedThisMonth));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,toDo,inProgress,paused,today,completedThisMonth);

@override
String toString() {
  return 'SummaryDto(toDo: $toDo, inProgress: $inProgress, paused: $paused, today: $today, completedThisMonth: $completedThisMonth)';
}


}

/// @nodoc
abstract mixin class _$SummaryDtoCopyWith<$Res> implements $SummaryDtoCopyWith<$Res> {
  factory _$SummaryDtoCopyWith(_SummaryDto value, $Res Function(_SummaryDto) _then) = __$SummaryDtoCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(fromJson: asInt) int? toDo,@JsonKey(fromJson: asInt) int? inProgress,@JsonKey(fromJson: asInt) int? paused,@JsonKey(fromJson: asInt) int? today,@JsonKey(fromJson: asInt) int? completedThisMonth
});




}
/// @nodoc
class __$SummaryDtoCopyWithImpl<$Res>
    implements _$SummaryDtoCopyWith<$Res> {
  __$SummaryDtoCopyWithImpl(this._self, this._then);

  final _SummaryDto _self;
  final $Res Function(_SummaryDto) _then;

/// Create a copy of SummaryDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? toDo = freezed,Object? inProgress = freezed,Object? paused = freezed,Object? today = freezed,Object? completedThisMonth = freezed,}) {
  return _then(_SummaryDto(
toDo: freezed == toDo ? _self.toDo : toDo // ignore: cast_nullable_to_non_nullable
as int?,inProgress: freezed == inProgress ? _self.inProgress : inProgress // ignore: cast_nullable_to_non_nullable
as int?,paused: freezed == paused ? _self.paused : paused // ignore: cast_nullable_to_non_nullable
as int?,today: freezed == today ? _self.today : today // ignore: cast_nullable_to_non_nullable
as int?,completedThisMonth: freezed == completedThisMonth ? _self.completedThisMonth : completedThisMonth // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

// dart format on
