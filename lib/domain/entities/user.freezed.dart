// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'user.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$User {

/// `user_id`, the login account.
 String get id; String get name;/// `technician_id`, which the office uses when assigning jobs ("technician #1").
 String? get technicianId; String? get email; String? get phone; String? get employeeCode; String? get serviceArea;/// Working hours as "HH:mm", e.g. 08:00 and 17:30.
 String? get workdayStart; String? get workdayEnd;
/// Create a copy of User
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UserCopyWith<User> get copyWith => _$UserCopyWithImpl<User>(this as User, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is User&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.technicianId, technicianId) || other.technicianId == technicianId)&&(identical(other.email, email) || other.email == email)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.employeeCode, employeeCode) || other.employeeCode == employeeCode)&&(identical(other.serviceArea, serviceArea) || other.serviceArea == serviceArea)&&(identical(other.workdayStart, workdayStart) || other.workdayStart == workdayStart)&&(identical(other.workdayEnd, workdayEnd) || other.workdayEnd == workdayEnd));
}


@override
int get hashCode => Object.hash(runtimeType,id,name,technicianId,email,phone,employeeCode,serviceArea,workdayStart,workdayEnd);

@override
String toString() {
  return 'User(id: $id, name: $name, technicianId: $technicianId, email: $email, phone: $phone, employeeCode: $employeeCode, serviceArea: $serviceArea, workdayStart: $workdayStart, workdayEnd: $workdayEnd)';
}


}

/// @nodoc
abstract mixin class $UserCopyWith<$Res>  {
  factory $UserCopyWith(User value, $Res Function(User) _then) = _$UserCopyWithImpl;
@useResult
$Res call({
 String id, String name, String? technicianId, String? email, String? phone, String? employeeCode, String? serviceArea, String? workdayStart, String? workdayEnd
});




}
/// @nodoc
class _$UserCopyWithImpl<$Res>
    implements $UserCopyWith<$Res> {
  _$UserCopyWithImpl(this._self, this._then);

  final User _self;
  final $Res Function(User) _then;

/// Create a copy of User
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? technicianId = freezed,Object? email = freezed,Object? phone = freezed,Object? employeeCode = freezed,Object? serviceArea = freezed,Object? workdayStart = freezed,Object? workdayEnd = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,technicianId: freezed == technicianId ? _self.technicianId : technicianId // ignore: cast_nullable_to_non_nullable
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


/// Adds pattern-matching-related methods to [User].
extension UserPatterns on User {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _User value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _User() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _User value)  $default,){
final _that = this;
switch (_that) {
case _User():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _User value)?  $default,){
final _that = this;
switch (_that) {
case _User() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String? technicianId,  String? email,  String? phone,  String? employeeCode,  String? serviceArea,  String? workdayStart,  String? workdayEnd)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _User() when $default != null:
return $default(_that.id,_that.name,_that.technicianId,_that.email,_that.phone,_that.employeeCode,_that.serviceArea,_that.workdayStart,_that.workdayEnd);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String? technicianId,  String? email,  String? phone,  String? employeeCode,  String? serviceArea,  String? workdayStart,  String? workdayEnd)  $default,) {final _that = this;
switch (_that) {
case _User():
return $default(_that.id,_that.name,_that.technicianId,_that.email,_that.phone,_that.employeeCode,_that.serviceArea,_that.workdayStart,_that.workdayEnd);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String? technicianId,  String? email,  String? phone,  String? employeeCode,  String? serviceArea,  String? workdayStart,  String? workdayEnd)?  $default,) {final _that = this;
switch (_that) {
case _User() when $default != null:
return $default(_that.id,_that.name,_that.technicianId,_that.email,_that.phone,_that.employeeCode,_that.serviceArea,_that.workdayStart,_that.workdayEnd);case _:
  return null;

}
}

}

/// @nodoc


class _User extends User {
  const _User({required this.id, required this.name, this.technicianId, this.email, this.phone, this.employeeCode, this.serviceArea, this.workdayStart, this.workdayEnd}): super._();
  

/// `user_id`, the login account.
@override final  String id;
@override final  String name;
/// `technician_id`, which the office uses when assigning jobs ("technician #1").
@override final  String? technicianId;
@override final  String? email;
@override final  String? phone;
@override final  String? employeeCode;
@override final  String? serviceArea;
/// Working hours as "HH:mm", e.g. 08:00 and 17:30.
@override final  String? workdayStart;
@override final  String? workdayEnd;

/// Create a copy of User
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UserCopyWith<_User> get copyWith => __$UserCopyWithImpl<_User>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _User&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.technicianId, technicianId) || other.technicianId == technicianId)&&(identical(other.email, email) || other.email == email)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.employeeCode, employeeCode) || other.employeeCode == employeeCode)&&(identical(other.serviceArea, serviceArea) || other.serviceArea == serviceArea)&&(identical(other.workdayStart, workdayStart) || other.workdayStart == workdayStart)&&(identical(other.workdayEnd, workdayEnd) || other.workdayEnd == workdayEnd));
}


@override
int get hashCode => Object.hash(runtimeType,id,name,technicianId,email,phone,employeeCode,serviceArea,workdayStart,workdayEnd);

@override
String toString() {
  return 'User(id: $id, name: $name, technicianId: $technicianId, email: $email, phone: $phone, employeeCode: $employeeCode, serviceArea: $serviceArea, workdayStart: $workdayStart, workdayEnd: $workdayEnd)';
}


}

/// @nodoc
abstract mixin class _$UserCopyWith<$Res> implements $UserCopyWith<$Res> {
  factory _$UserCopyWith(_User value, $Res Function(_User) _then) = __$UserCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String? technicianId, String? email, String? phone, String? employeeCode, String? serviceArea, String? workdayStart, String? workdayEnd
});




}
/// @nodoc
class __$UserCopyWithImpl<$Res>
    implements _$UserCopyWith<$Res> {
  __$UserCopyWithImpl(this._self, this._then);

  final _User _self;
  final $Res Function(_User) _then;

/// Create a copy of User
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? technicianId = freezed,Object? email = freezed,Object? phone = freezed,Object? employeeCode = freezed,Object? serviceArea = freezed,Object? workdayStart = freezed,Object? workdayEnd = freezed,}) {
  return _then(_User(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,technicianId: freezed == technicianId ? _self.technicianId : technicianId // ignore: cast_nullable_to_non_nullable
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
