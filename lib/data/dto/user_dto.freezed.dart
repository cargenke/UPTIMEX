// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'user_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$UserDto {

@JsonKey(readValue: _readId, fromJson: asId) String get id;@JsonKey(fromJson: asString) String? get technicianId;@JsonKey(fromJson: asString) String? get name;@JsonKey(fromJson: asString) String? get email;@JsonKey(fromJson: asString) String? get phone;@JsonKey(fromJson: asString) String? get employeeCode;@JsonKey(fromJson: asString) String? get serviceArea;@JsonKey(readValue: _readHours, fromJson: asString) String? get workdayStart;@JsonKey(readValue: _readHours, fromJson: asString) String? get workdayEnd;
/// Create a copy of UserDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UserDtoCopyWith<UserDto> get copyWith => _$UserDtoCopyWithImpl<UserDto>(this as UserDto, _$identity);

  /// Serializes this UserDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UserDto&&(identical(other.id, id) || other.id == id)&&(identical(other.technicianId, technicianId) || other.technicianId == technicianId)&&(identical(other.name, name) || other.name == name)&&(identical(other.email, email) || other.email == email)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.employeeCode, employeeCode) || other.employeeCode == employeeCode)&&(identical(other.serviceArea, serviceArea) || other.serviceArea == serviceArea)&&(identical(other.workdayStart, workdayStart) || other.workdayStart == workdayStart)&&(identical(other.workdayEnd, workdayEnd) || other.workdayEnd == workdayEnd));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,technicianId,name,email,phone,employeeCode,serviceArea,workdayStart,workdayEnd);

@override
String toString() {
  return 'UserDto(id: $id, technicianId: $technicianId, name: $name, email: $email, phone: $phone, employeeCode: $employeeCode, serviceArea: $serviceArea, workdayStart: $workdayStart, workdayEnd: $workdayEnd)';
}


}

/// @nodoc
abstract mixin class $UserDtoCopyWith<$Res>  {
  factory $UserDtoCopyWith(UserDto value, $Res Function(UserDto) _then) = _$UserDtoCopyWithImpl;
@useResult
$Res call({
@JsonKey(readValue: _readId, fromJson: asId) String id,@JsonKey(fromJson: asString) String? technicianId,@JsonKey(fromJson: asString) String? name,@JsonKey(fromJson: asString) String? email,@JsonKey(fromJson: asString) String? phone,@JsonKey(fromJson: asString) String? employeeCode,@JsonKey(fromJson: asString) String? serviceArea,@JsonKey(readValue: _readHours, fromJson: asString) String? workdayStart,@JsonKey(readValue: _readHours, fromJson: asString) String? workdayEnd
});




}
/// @nodoc
class _$UserDtoCopyWithImpl<$Res>
    implements $UserDtoCopyWith<$Res> {
  _$UserDtoCopyWithImpl(this._self, this._then);

  final UserDto _self;
  final $Res Function(UserDto) _then;

/// Create a copy of UserDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? technicianId = freezed,Object? name = freezed,Object? email = freezed,Object? phone = freezed,Object? employeeCode = freezed,Object? serviceArea = freezed,Object? workdayStart = freezed,Object? workdayEnd = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,technicianId: freezed == technicianId ? _self.technicianId : technicianId // ignore: cast_nullable_to_non_nullable
as String?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,employeeCode: freezed == employeeCode ? _self.employeeCode : employeeCode // ignore: cast_nullable_to_non_nullable
as String?,serviceArea: freezed == serviceArea ? _self.serviceArea : serviceArea // ignore: cast_nullable_to_non_nullable
as String?,workdayStart: freezed == workdayStart ? _self.workdayStart : workdayStart // ignore: cast_nullable_to_non_nullable
as String?,workdayEnd: freezed == workdayEnd ? _self.workdayEnd : workdayEnd // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [UserDto].
extension UserDtoPatterns on UserDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UserDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UserDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UserDto value)  $default,){
final _that = this;
switch (_that) {
case _UserDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UserDto value)?  $default,){
final _that = this;
switch (_that) {
case _UserDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(readValue: _readId, fromJson: asId)  String id, @JsonKey(fromJson: asString)  String? technicianId, @JsonKey(fromJson: asString)  String? name, @JsonKey(fromJson: asString)  String? email, @JsonKey(fromJson: asString)  String? phone, @JsonKey(fromJson: asString)  String? employeeCode, @JsonKey(fromJson: asString)  String? serviceArea, @JsonKey(readValue: _readHours, fromJson: asString)  String? workdayStart, @JsonKey(readValue: _readHours, fromJson: asString)  String? workdayEnd)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UserDto() when $default != null:
return $default(_that.id,_that.technicianId,_that.name,_that.email,_that.phone,_that.employeeCode,_that.serviceArea,_that.workdayStart,_that.workdayEnd);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(readValue: _readId, fromJson: asId)  String id, @JsonKey(fromJson: asString)  String? technicianId, @JsonKey(fromJson: asString)  String? name, @JsonKey(fromJson: asString)  String? email, @JsonKey(fromJson: asString)  String? phone, @JsonKey(fromJson: asString)  String? employeeCode, @JsonKey(fromJson: asString)  String? serviceArea, @JsonKey(readValue: _readHours, fromJson: asString)  String? workdayStart, @JsonKey(readValue: _readHours, fromJson: asString)  String? workdayEnd)  $default,) {final _that = this;
switch (_that) {
case _UserDto():
return $default(_that.id,_that.technicianId,_that.name,_that.email,_that.phone,_that.employeeCode,_that.serviceArea,_that.workdayStart,_that.workdayEnd);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(readValue: _readId, fromJson: asId)  String id, @JsonKey(fromJson: asString)  String? technicianId, @JsonKey(fromJson: asString)  String? name, @JsonKey(fromJson: asString)  String? email, @JsonKey(fromJson: asString)  String? phone, @JsonKey(fromJson: asString)  String? employeeCode, @JsonKey(fromJson: asString)  String? serviceArea, @JsonKey(readValue: _readHours, fromJson: asString)  String? workdayStart, @JsonKey(readValue: _readHours, fromJson: asString)  String? workdayEnd)?  $default,) {final _that = this;
switch (_that) {
case _UserDto() when $default != null:
return $default(_that.id,_that.technicianId,_that.name,_that.email,_that.phone,_that.employeeCode,_that.serviceArea,_that.workdayStart,_that.workdayEnd);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _UserDto extends UserDto {
  const _UserDto({@JsonKey(readValue: _readId, fromJson: asId) this.id = '', @JsonKey(fromJson: asString) this.technicianId, @JsonKey(fromJson: asString) this.name, @JsonKey(fromJson: asString) this.email, @JsonKey(fromJson: asString) this.phone, @JsonKey(fromJson: asString) this.employeeCode, @JsonKey(fromJson: asString) this.serviceArea, @JsonKey(readValue: _readHours, fromJson: asString) this.workdayStart, @JsonKey(readValue: _readHours, fromJson: asString) this.workdayEnd}): super._();
  factory _UserDto.fromJson(Map<String, dynamic> json) => _$UserDtoFromJson(json);

@override@JsonKey(readValue: _readId, fromJson: asId) final  String id;
@override@JsonKey(fromJson: asString) final  String? technicianId;
@override@JsonKey(fromJson: asString) final  String? name;
@override@JsonKey(fromJson: asString) final  String? email;
@override@JsonKey(fromJson: asString) final  String? phone;
@override@JsonKey(fromJson: asString) final  String? employeeCode;
@override@JsonKey(fromJson: asString) final  String? serviceArea;
@override@JsonKey(readValue: _readHours, fromJson: asString) final  String? workdayStart;
@override@JsonKey(readValue: _readHours, fromJson: asString) final  String? workdayEnd;

/// Create a copy of UserDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UserDtoCopyWith<_UserDto> get copyWith => __$UserDtoCopyWithImpl<_UserDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UserDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _UserDto&&(identical(other.id, id) || other.id == id)&&(identical(other.technicianId, technicianId) || other.technicianId == technicianId)&&(identical(other.name, name) || other.name == name)&&(identical(other.email, email) || other.email == email)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.employeeCode, employeeCode) || other.employeeCode == employeeCode)&&(identical(other.serviceArea, serviceArea) || other.serviceArea == serviceArea)&&(identical(other.workdayStart, workdayStart) || other.workdayStart == workdayStart)&&(identical(other.workdayEnd, workdayEnd) || other.workdayEnd == workdayEnd));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,technicianId,name,email,phone,employeeCode,serviceArea,workdayStart,workdayEnd);

@override
String toString() {
  return 'UserDto(id: $id, technicianId: $technicianId, name: $name, email: $email, phone: $phone, employeeCode: $employeeCode, serviceArea: $serviceArea, workdayStart: $workdayStart, workdayEnd: $workdayEnd)';
}


}

/// @nodoc
abstract mixin class _$UserDtoCopyWith<$Res> implements $UserDtoCopyWith<$Res> {
  factory _$UserDtoCopyWith(_UserDto value, $Res Function(_UserDto) _then) = __$UserDtoCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(readValue: _readId, fromJson: asId) String id,@JsonKey(fromJson: asString) String? technicianId,@JsonKey(fromJson: asString) String? name,@JsonKey(fromJson: asString) String? email,@JsonKey(fromJson: asString) String? phone,@JsonKey(fromJson: asString) String? employeeCode,@JsonKey(fromJson: asString) String? serviceArea,@JsonKey(readValue: _readHours, fromJson: asString) String? workdayStart,@JsonKey(readValue: _readHours, fromJson: asString) String? workdayEnd
});




}
/// @nodoc
class __$UserDtoCopyWithImpl<$Res>
    implements _$UserDtoCopyWith<$Res> {
  __$UserDtoCopyWithImpl(this._self, this._then);

  final _UserDto _self;
  final $Res Function(_UserDto) _then;

/// Create a copy of UserDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? technicianId = freezed,Object? name = freezed,Object? email = freezed,Object? phone = freezed,Object? employeeCode = freezed,Object? serviceArea = freezed,Object? workdayStart = freezed,Object? workdayEnd = freezed,}) {
  return _then(_UserDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,technicianId: freezed == technicianId ? _self.technicianId : technicianId // ignore: cast_nullable_to_non_nullable
as String?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,employeeCode: freezed == employeeCode ? _self.employeeCode : employeeCode // ignore: cast_nullable_to_non_nullable
as String?,serviceArea: freezed == serviceArea ? _self.serviceArea : serviceArea // ignore: cast_nullable_to_non_nullable
as String?,workdayStart: freezed == workdayStart ? _self.workdayStart : workdayStart // ignore: cast_nullable_to_non_nullable
as String?,workdayEnd: freezed == workdayEnd ? _self.workdayEnd : workdayEnd // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
