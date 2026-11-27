// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'catalogue_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CatalogueItemDto _$CatalogueItemDtoFromJson(Map<String, dynamic> json) => _CatalogueItemDto(
  id: json['id'] == null ? '' : asId(json['id']),
  code: asString(json['code']),
  name: asString(json['name']),
  price: asDouble(json['price']),
  stock: asDouble(json['stock']),
);

Map<String, dynamic> _$CatalogueItemDtoToJson(_CatalogueItemDto instance) => <String, dynamic>{
  'id': instance.id,
  'code': instance.code,
  'name': instance.name,
  'price': instance.price,
  'stock': instance.stock,
};
