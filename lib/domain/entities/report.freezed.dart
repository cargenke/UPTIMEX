// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'report.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ReportDraft implements DiagnosticableTreeMixin {

 String get technicianNotes; String get technicianRecommendation; String get customerComments; int? get travelMinutes; int? get workMinutes; int? get breakMinutes; Map<String, Object?> get answers;/// One of the job's `sub_job_options` ids. Required to complete when the job type has any.
 String? get subJobId;/// Where the work was done (max 255). Required to complete.
 String get workLocation; double? get workLatitude; double? get workLongitude;
/// Create a copy of ReportDraft
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReportDraftCopyWith<ReportDraft> get copyWith => _$ReportDraftCopyWithImpl<ReportDraft>(this as ReportDraft, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'ReportDraft'))
    ..add(DiagnosticsProperty('technicianNotes', technicianNotes))..add(DiagnosticsProperty('technicianRecommendation', technicianRecommendation))..add(DiagnosticsProperty('customerComments', customerComments))..add(DiagnosticsProperty('travelMinutes', travelMinutes))..add(DiagnosticsProperty('workMinutes', workMinutes))..add(DiagnosticsProperty('breakMinutes', breakMinutes))..add(DiagnosticsProperty('answers', answers))..add(DiagnosticsProperty('subJobId', subJobId))..add(DiagnosticsProperty('workLocation', workLocation))..add(DiagnosticsProperty('workLatitude', workLatitude))..add(DiagnosticsProperty('workLongitude', workLongitude));
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReportDraft&&(identical(other.technicianNotes, technicianNotes) || other.technicianNotes == technicianNotes)&&(identical(other.technicianRecommendation, technicianRecommendation) || other.technicianRecommendation == technicianRecommendation)&&(identical(other.customerComments, customerComments) || other.customerComments == customerComments)&&(identical(other.travelMinutes, travelMinutes) || other.travelMinutes == travelMinutes)&&(identical(other.workMinutes, workMinutes) || other.workMinutes == workMinutes)&&(identical(other.breakMinutes, breakMinutes) || other.breakMinutes == breakMinutes)&&const DeepCollectionEquality().equals(other.answers, answers)&&(identical(other.subJobId, subJobId) || other.subJobId == subJobId)&&(identical(other.workLocation, workLocation) || other.workLocation == workLocation)&&(identical(other.workLatitude, workLatitude) || other.workLatitude == workLatitude)&&(identical(other.workLongitude, workLongitude) || other.workLongitude == workLongitude));
}


@override
int get hashCode => Object.hash(runtimeType,technicianNotes,technicianRecommendation,customerComments,travelMinutes,workMinutes,breakMinutes,const DeepCollectionEquality().hash(answers),subJobId,workLocation,workLatitude,workLongitude);

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'ReportDraft(technicianNotes: $technicianNotes, technicianRecommendation: $technicianRecommendation, customerComments: $customerComments, travelMinutes: $travelMinutes, workMinutes: $workMinutes, breakMinutes: $breakMinutes, answers: $answers, subJobId: $subJobId, workLocation: $workLocation, workLatitude: $workLatitude, workLongitude: $workLongitude)';
}


}

/// @nodoc
abstract mixin class $ReportDraftCopyWith<$Res>  {
  factory $ReportDraftCopyWith(ReportDraft value, $Res Function(ReportDraft) _then) = _$ReportDraftCopyWithImpl;
@useResult
$Res call({
 String technicianNotes, String technicianRecommendation, String customerComments, int? travelMinutes, int? workMinutes, int? breakMinutes, Map<String, Object?> answers, String? subJobId, String workLocation, double? workLatitude, double? workLongitude
});




}
/// @nodoc
class _$ReportDraftCopyWithImpl<$Res>
    implements $ReportDraftCopyWith<$Res> {
  _$ReportDraftCopyWithImpl(this._self, this._then);

  final ReportDraft _self;
  final $Res Function(ReportDraft) _then;

/// Create a copy of ReportDraft
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? technicianNotes = null,Object? technicianRecommendation = null,Object? customerComments = null,Object? travelMinutes = freezed,Object? workMinutes = freezed,Object? breakMinutes = freezed,Object? answers = null,Object? subJobId = freezed,Object? workLocation = null,Object? workLatitude = freezed,Object? workLongitude = freezed,}) {
  return _then(_self.copyWith(
technicianNotes: null == technicianNotes ? _self.technicianNotes : technicianNotes // ignore: cast_nullable_to_non_nullable
as String,technicianRecommendation: null == technicianRecommendation ? _self.technicianRecommendation : technicianRecommendation // ignore: cast_nullable_to_non_nullable
as String,customerComments: null == customerComments ? _self.customerComments : customerComments // ignore: cast_nullable_to_non_nullable
as String,travelMinutes: freezed == travelMinutes ? _self.travelMinutes : travelMinutes // ignore: cast_nullable_to_non_nullable
as int?,workMinutes: freezed == workMinutes ? _self.workMinutes : workMinutes // ignore: cast_nullable_to_non_nullable
as int?,breakMinutes: freezed == breakMinutes ? _self.breakMinutes : breakMinutes // ignore: cast_nullable_to_non_nullable
as int?,answers: null == answers ? _self.answers : answers // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>,subJobId: freezed == subJobId ? _self.subJobId : subJobId // ignore: cast_nullable_to_non_nullable
as String?,workLocation: null == workLocation ? _self.workLocation : workLocation // ignore: cast_nullable_to_non_nullable
as String,workLatitude: freezed == workLatitude ? _self.workLatitude : workLatitude // ignore: cast_nullable_to_non_nullable
as double?,workLongitude: freezed == workLongitude ? _self.workLongitude : workLongitude // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}

}


/// Adds pattern-matching-related methods to [ReportDraft].
extension ReportDraftPatterns on ReportDraft {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ReportDraft value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ReportDraft() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ReportDraft value)  $default,){
final _that = this;
switch (_that) {
case _ReportDraft():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ReportDraft value)?  $default,){
final _that = this;
switch (_that) {
case _ReportDraft() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String technicianNotes,  String technicianRecommendation,  String customerComments,  int? travelMinutes,  int? workMinutes,  int? breakMinutes,  Map<String, Object?> answers,  String? subJobId,  String workLocation,  double? workLatitude,  double? workLongitude)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ReportDraft() when $default != null:
return $default(_that.technicianNotes,_that.technicianRecommendation,_that.customerComments,_that.travelMinutes,_that.workMinutes,_that.breakMinutes,_that.answers,_that.subJobId,_that.workLocation,_that.workLatitude,_that.workLongitude);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String technicianNotes,  String technicianRecommendation,  String customerComments,  int? travelMinutes,  int? workMinutes,  int? breakMinutes,  Map<String, Object?> answers,  String? subJobId,  String workLocation,  double? workLatitude,  double? workLongitude)  $default,) {final _that = this;
switch (_that) {
case _ReportDraft():
return $default(_that.technicianNotes,_that.technicianRecommendation,_that.customerComments,_that.travelMinutes,_that.workMinutes,_that.breakMinutes,_that.answers,_that.subJobId,_that.workLocation,_that.workLatitude,_that.workLongitude);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String technicianNotes,  String technicianRecommendation,  String customerComments,  int? travelMinutes,  int? workMinutes,  int? breakMinutes,  Map<String, Object?> answers,  String? subJobId,  String workLocation,  double? workLatitude,  double? workLongitude)?  $default,) {final _that = this;
switch (_that) {
case _ReportDraft() when $default != null:
return $default(_that.technicianNotes,_that.technicianRecommendation,_that.customerComments,_that.travelMinutes,_that.workMinutes,_that.breakMinutes,_that.answers,_that.subJobId,_that.workLocation,_that.workLatitude,_that.workLongitude);case _:
  return null;

}
}

}

/// @nodoc


class _ReportDraft extends ReportDraft with DiagnosticableTreeMixin {
  const _ReportDraft({this.technicianNotes = '', this.technicianRecommendation = '', this.customerComments = '', this.travelMinutes, this.workMinutes, this.breakMinutes, final  Map<String, Object?> answers = const <String, Object?>{}, this.subJobId, this.workLocation = '', this.workLatitude, this.workLongitude}): _answers = answers,super._();
  

@override@JsonKey() final  String technicianNotes;
@override@JsonKey() final  String technicianRecommendation;
@override@JsonKey() final  String customerComments;
@override final  int? travelMinutes;
@override final  int? workMinutes;
@override final  int? breakMinutes;
 final  Map<String, Object?> _answers;
@override@JsonKey() Map<String, Object?> get answers {
  if (_answers is EqualUnmodifiableMapView) return _answers;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_answers);
}

/// One of the job's `sub_job_options` ids. Required to complete when the job type has any.
@override final  String? subJobId;
/// Where the work was done (max 255). Required to complete.
@override@JsonKey() final  String workLocation;
@override final  double? workLatitude;
@override final  double? workLongitude;

/// Create a copy of ReportDraft
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReportDraftCopyWith<_ReportDraft> get copyWith => __$ReportDraftCopyWithImpl<_ReportDraft>(this, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'ReportDraft'))
    ..add(DiagnosticsProperty('technicianNotes', technicianNotes))..add(DiagnosticsProperty('technicianRecommendation', technicianRecommendation))..add(DiagnosticsProperty('customerComments', customerComments))..add(DiagnosticsProperty('travelMinutes', travelMinutes))..add(DiagnosticsProperty('workMinutes', workMinutes))..add(DiagnosticsProperty('breakMinutes', breakMinutes))..add(DiagnosticsProperty('answers', answers))..add(DiagnosticsProperty('subJobId', subJobId))..add(DiagnosticsProperty('workLocation', workLocation))..add(DiagnosticsProperty('workLatitude', workLatitude))..add(DiagnosticsProperty('workLongitude', workLongitude));
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReportDraft&&(identical(other.technicianNotes, technicianNotes) || other.technicianNotes == technicianNotes)&&(identical(other.technicianRecommendation, technicianRecommendation) || other.technicianRecommendation == technicianRecommendation)&&(identical(other.customerComments, customerComments) || other.customerComments == customerComments)&&(identical(other.travelMinutes, travelMinutes) || other.travelMinutes == travelMinutes)&&(identical(other.workMinutes, workMinutes) || other.workMinutes == workMinutes)&&(identical(other.breakMinutes, breakMinutes) || other.breakMinutes == breakMinutes)&&const DeepCollectionEquality().equals(other._answers, _answers)&&(identical(other.subJobId, subJobId) || other.subJobId == subJobId)&&(identical(other.workLocation, workLocation) || other.workLocation == workLocation)&&(identical(other.workLatitude, workLatitude) || other.workLatitude == workLatitude)&&(identical(other.workLongitude, workLongitude) || other.workLongitude == workLongitude));
}


@override
int get hashCode => Object.hash(runtimeType,technicianNotes,technicianRecommendation,customerComments,travelMinutes,workMinutes,breakMinutes,const DeepCollectionEquality().hash(_answers),subJobId,workLocation,workLatitude,workLongitude);

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'ReportDraft(technicianNotes: $technicianNotes, technicianRecommendation: $technicianRecommendation, customerComments: $customerComments, travelMinutes: $travelMinutes, workMinutes: $workMinutes, breakMinutes: $breakMinutes, answers: $answers, subJobId: $subJobId, workLocation: $workLocation, workLatitude: $workLatitude, workLongitude: $workLongitude)';
}


}

/// @nodoc
abstract mixin class _$ReportDraftCopyWith<$Res> implements $ReportDraftCopyWith<$Res> {
  factory _$ReportDraftCopyWith(_ReportDraft value, $Res Function(_ReportDraft) _then) = __$ReportDraftCopyWithImpl;
@override @useResult
$Res call({
 String technicianNotes, String technicianRecommendation, String customerComments, int? travelMinutes, int? workMinutes, int? breakMinutes, Map<String, Object?> answers, String? subJobId, String workLocation, double? workLatitude, double? workLongitude
});




}
/// @nodoc
class __$ReportDraftCopyWithImpl<$Res>
    implements _$ReportDraftCopyWith<$Res> {
  __$ReportDraftCopyWithImpl(this._self, this._then);

  final _ReportDraft _self;
  final $Res Function(_ReportDraft) _then;

/// Create a copy of ReportDraft
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? technicianNotes = null,Object? technicianRecommendation = null,Object? customerComments = null,Object? travelMinutes = freezed,Object? workMinutes = freezed,Object? breakMinutes = freezed,Object? answers = null,Object? subJobId = freezed,Object? workLocation = null,Object? workLatitude = freezed,Object? workLongitude = freezed,}) {
  return _then(_ReportDraft(
technicianNotes: null == technicianNotes ? _self.technicianNotes : technicianNotes // ignore: cast_nullable_to_non_nullable
as String,technicianRecommendation: null == technicianRecommendation ? _self.technicianRecommendation : technicianRecommendation // ignore: cast_nullable_to_non_nullable
as String,customerComments: null == customerComments ? _self.customerComments : customerComments // ignore: cast_nullable_to_non_nullable
as String,travelMinutes: freezed == travelMinutes ? _self.travelMinutes : travelMinutes // ignore: cast_nullable_to_non_nullable
as int?,workMinutes: freezed == workMinutes ? _self.workMinutes : workMinutes // ignore: cast_nullable_to_non_nullable
as int?,breakMinutes: freezed == breakMinutes ? _self.breakMinutes : breakMinutes // ignore: cast_nullable_to_non_nullable
as int?,answers: null == answers ? _self._answers : answers // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>,subJobId: freezed == subJobId ? _self.subJobId : subJobId // ignore: cast_nullable_to_non_nullable
as String?,workLocation: null == workLocation ? _self.workLocation : workLocation // ignore: cast_nullable_to_non_nullable
as String,workLatitude: freezed == workLatitude ? _self.workLatitude : workLatitude // ignore: cast_nullable_to_non_nullable
as double?,workLongitude: freezed == workLongitude ? _self.workLongitude : workLongitude // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}


}

// dart format on
