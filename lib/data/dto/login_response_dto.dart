import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:uptimex/core/utils/json_read.dart';
import 'package:uptimex/data/dto/user_dto.dart';

part 'login_response_dto.freezed.dart';
part 'login_response_dto.g.dart';

// Confirmed against hive-test (2026-11-12), test/fixtures/real/login_success.json:
// { token, token_type: "Bearer", expires_at: ISO-8601 (30 days), technician: {...} }
// Wrong password: HTTP 401 { message }. Missing fields: HTTP 422 { message, errors }.

UserDto? _technicianFromJson(Object? v) {
  final map = asMap(v);
  return map == null ? null : UserDto.fromJson(map);
}

Object? _readTechnician(Map<dynamic, dynamic> j, String _) => readFirst(j, ['technician', 'user']);

@freezed
abstract class LoginResponseDto with _$LoginResponseDto {
  const factory LoginResponseDto({
    @JsonKey(fromJson: asString) String? token,
    @JsonKey(fromJson: asString) String? tokenType,
    @JsonKey(fromJson: asDateTime, includeToJson: false) DateTime? expiresAt,
    @JsonKey(
      readValue: _readTechnician,
      fromJson: _technicianFromJson,
      includeToJson: false,
    )
    UserDto? technician,
  }) = _LoginResponseDto;

  factory LoginResponseDto.fromJson(Map<String, dynamic> json) => _$LoginResponseDtoFromJson(json);

  static LoginResponseDto fromBody(Object? body) {
    final outer = asMap(body) ?? const <String, dynamic>{};
    final parsed = LoginResponseDto.fromJson(outer);
    if (parsed.token != null) return parsed;
    final inner = asMap(unwrapData(body));
    return inner == null ? parsed : LoginResponseDto.fromJson(inner);
  }
}
