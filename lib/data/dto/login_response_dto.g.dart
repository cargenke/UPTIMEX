// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'login_response_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_LoginResponseDto _$LoginResponseDtoFromJson(Map<String, dynamic> json) => _LoginResponseDto(
  token: asString(json['token']),
  tokenType: asString(json['token_type']),
  expiresAt: asDateTime(json['expires_at']),
  technician: _technicianFromJson(_readTechnician(json, 'technician')),
);

Map<String, dynamic> _$LoginResponseDtoToJson(_LoginResponseDto instance) => <String, dynamic>{
  'token': instance.token,
  'token_type': instance.tokenType,
};
