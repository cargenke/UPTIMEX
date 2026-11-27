import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:uptimex/core/utils/json_read.dart';
import 'package:uptimex/domain/entities/user.dart';

part 'user_dto.freezed.dart';
part 'user_dto.g.dart';

// Confirmed against hive-test GET /me and POST /auth/login (2026-11-12):
// { user_id, technician_id, name, email, phone, employee_code, service_area,
//   working_hours: { start: "08:00", end: "17:30" } }
// Fixtures: test/fixtures/real/me.json, login_success.json

Object? _readId(Map<dynamic, dynamic> j, String _) => readFirst(j, ['user_id', 'id']);

Object? _readHours(Map<dynamic, dynamic> j, String key) =>
    asMap(j['working_hours'])?[key == 'workday_start' ? 'start' : 'end'];

@freezed
abstract class UserDto with _$UserDto {
  const factory UserDto({
    @JsonKey(readValue: _readId, fromJson: asId) @Default('') String id,
    @JsonKey(fromJson: asString) String? technicianId,
    @JsonKey(fromJson: asString) String? name,
    @JsonKey(fromJson: asString) String? email,
    @JsonKey(fromJson: asString) String? phone,
    @JsonKey(fromJson: asString) String? employeeCode,
    @JsonKey(fromJson: asString) String? serviceArea,
    @JsonKey(readValue: _readHours, fromJson: asString) String? workdayStart,
    @JsonKey(readValue: _readHours, fromJson: asString) String? workdayEnd,
  }) = _UserDto;

  const UserDto._();

  factory UserDto.fromJson(Map<String, dynamic> json) => _$UserDtoFromJson(json);

  User toEntity() => User(
    id: id,
    technicianId: technicianId,
    name: name ?? email ?? '',
    email: email,
    phone: phone,
    employeeCode: employeeCode,
    serviceArea: serviceArea,
    workdayStart: workdayStart,
    workdayEnd: workdayEnd,
  );
}

/// GET /me returns `{ data: {...} }`. A bare object and a `technician` wrapper
/// are also accepted.
UserDto? userDtoFromBody(Object? body) {
  var map = asMap(unwrapData(body));
  if (map == null) return null;
  final nested = asMap(map['technician']) ?? asMap(map['user']);
  if (nested != null) map = nested;
  return UserDto.fromJson(map);
}
