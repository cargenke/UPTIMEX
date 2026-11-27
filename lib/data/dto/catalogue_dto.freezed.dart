// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'catalogue_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CatalogueItemDto {

@JsonKey(fromJson: asId) String get id;@JsonKey(fromJson: asString) String? get code;@JsonKey(fromJson: asString) String? get name;@JsonKey(fromJson: asDouble) double? get price;@JsonKey(fromJson: asDouble) double? get stock;
/// Create a copy of CatalogueItemDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CatalogueItemDtoCopyWith<CatalogueItemDto> get copyWith => _$CatalogueItemDtoCopyWithImpl<CatalogueItemDto>(this as CatalogueItemDto, _$identity);

  /// Serializes this CatalogueItemDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CatalogueItemDto&&(identical(other.id, id) || other.id == id)&&(identical(other.code, code) || other.code == code)&&(identical(other.name, name) || other.name == name)&&(identical(other.price, price) || other.price == price)&&(identical(other.stock, stock) || other.stock == stock));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,code,name,price,stock);

@override
String toString() {
  return 'CatalogueItemDto(id: $id, code: $code, name: $name, price: $price, stock: $stock)';
}


}

/// @nodoc
abstract mixin class $CatalogueItemDtoCopyWith<$Res>  {
  factory $CatalogueItemDtoCopyWith(CatalogueItemDto value, $Res Function(CatalogueItemDto) _then) = _$CatalogueItemDtoCopyWithImpl;
@useResult
$Res call({
@JsonKey(fromJson: asId) String id,@JsonKey(fromJson: asString) String? code,@JsonKey(fromJson: asString) String? name,@JsonKey(fromJson: asDouble) double? price,@JsonKey(fromJson: asDouble) double? stock
});




}
/// @nodoc
class _$CatalogueItemDtoCopyWithImpl<$Res>
    implements $CatalogueItemDtoCopyWith<$Res> {
  _$CatalogueItemDtoCopyWithImpl(this._self, this._then);

  final CatalogueItemDto _self;
  final $Res Function(CatalogueItemDto) _then;

/// Create a copy of CatalogueItemDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? code = freezed,Object? name = freezed,Object? price = freezed,Object? stock = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,code: freezed == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,price: freezed == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as double?,stock: freezed == stock ? _self.stock : stock // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}

}


/// Adds pattern-matching-related methods to [CatalogueItemDto].
extension CatalogueItemDtoPatterns on CatalogueItemDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CatalogueItemDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CatalogueItemDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CatalogueItemDto value)  $default,){
final _that = this;
switch (_that) {
case _CatalogueItemDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CatalogueItemDto value)?  $default,){
final _that = this;
switch (_that) {
case _CatalogueItemDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(fromJson: asId)  String id, @JsonKey(fromJson: asString)  String? code, @JsonKey(fromJson: asString)  String? name, @JsonKey(fromJson: asDouble)  double? price, @JsonKey(fromJson: asDouble)  double? stock)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CatalogueItemDto() when $default != null:
return $default(_that.id,_that.code,_that.name,_that.price,_that.stock);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(fromJson: asId)  String id, @JsonKey(fromJson: asString)  String? code, @JsonKey(fromJson: asString)  String? name, @JsonKey(fromJson: asDouble)  double? price, @JsonKey(fromJson: asDouble)  double? stock)  $default,) {final _that = this;
switch (_that) {
case _CatalogueItemDto():
return $default(_that.id,_that.code,_that.name,_that.price,_that.stock);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(fromJson: asId)  String id, @JsonKey(fromJson: asString)  String? code, @JsonKey(fromJson: asString)  String? name, @JsonKey(fromJson: asDouble)  double? price, @JsonKey(fromJson: asDouble)  double? stock)?  $default,) {final _that = this;
switch (_that) {
case _CatalogueItemDto() when $default != null:
return $default(_that.id,_that.code,_that.name,_that.price,_that.stock);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CatalogueItemDto implements CatalogueItemDto {
  const _CatalogueItemDto({@JsonKey(fromJson: asId) this.id = '', @JsonKey(fromJson: asString) this.code, @JsonKey(fromJson: asString) this.name, @JsonKey(fromJson: asDouble) this.price, @JsonKey(fromJson: asDouble) this.stock});
  factory _CatalogueItemDto.fromJson(Map<String, dynamic> json) => _$CatalogueItemDtoFromJson(json);

@override@JsonKey(fromJson: asId) final  String id;
@override@JsonKey(fromJson: asString) final  String? code;
@override@JsonKey(fromJson: asString) final  String? name;
@override@JsonKey(fromJson: asDouble) final  double? price;
@override@JsonKey(fromJson: asDouble) final  double? stock;

/// Create a copy of CatalogueItemDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CatalogueItemDtoCopyWith<_CatalogueItemDto> get copyWith => __$CatalogueItemDtoCopyWithImpl<_CatalogueItemDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CatalogueItemDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CatalogueItemDto&&(identical(other.id, id) || other.id == id)&&(identical(other.code, code) || other.code == code)&&(identical(other.name, name) || other.name == name)&&(identical(other.price, price) || other.price == price)&&(identical(other.stock, stock) || other.stock == stock));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,code,name,price,stock);

@override
String toString() {
  return 'CatalogueItemDto(id: $id, code: $code, name: $name, price: $price, stock: $stock)';
}


}

/// @nodoc
abstract mixin class _$CatalogueItemDtoCopyWith<$Res> implements $CatalogueItemDtoCopyWith<$Res> {
  factory _$CatalogueItemDtoCopyWith(_CatalogueItemDto value, $Res Function(_CatalogueItemDto) _then) = __$CatalogueItemDtoCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(fromJson: asId) String id,@JsonKey(fromJson: asString) String? code,@JsonKey(fromJson: asString) String? name,@JsonKey(fromJson: asDouble) double? price,@JsonKey(fromJson: asDouble) double? stock
});




}
/// @nodoc
class __$CatalogueItemDtoCopyWithImpl<$Res>
    implements _$CatalogueItemDtoCopyWith<$Res> {
  __$CatalogueItemDtoCopyWithImpl(this._self, this._then);

  final _CatalogueItemDto _self;
  final $Res Function(_CatalogueItemDto) _then;

/// Create a copy of CatalogueItemDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? code = freezed,Object? name = freezed,Object? price = freezed,Object? stock = freezed,}) {
  return _then(_CatalogueItemDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,code: freezed == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,price: freezed == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as double?,stock: freezed == stock ? _self.stock : stock // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}


}

// dart format on
