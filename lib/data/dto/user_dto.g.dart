// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_UserDto _$UserDtoFromJson(Map<String, dynamic> json) => _UserDto(
  id: _readId(json, 'id') == null ? '' : asId(_readId(json, 'id')),
  technicianId: asString(json['technician_id']),
  name: asString(json['name']),
  email: asString(json['email']),
  phone: asString(json['phone']),
  employeeCode: asString(json['employee_code']),
  serviceArea: asString(json['service_area']),
  workdayStart: asString(_readHours(json, 'workday_start')),
  workdayEnd: asString(_readHours(json, 'workday_end')),
);

Map<String, dynamic> _$UserDtoToJson(_UserDto instance) => <String, dynamic>{
  'id': instance.id,
  'technician_id': instance.technicianId,
  'name': instance.name,
  'email': instance.email,
  'phone': instance.phone,
  'employee_code': instance.employeeCode,
  'service_area': instance.serviceArea,
  'workday_start': instance.workdayStart,
  'workday_end': instance.workdayEnd,
};
