import 'package:freezed_annotation/freezed_annotation.dart';

part 'user.freezed.dart';

/// The signed-in technician (GET /me, and `technician` in the login response).
@freezed
abstract class User with _$User {
  const factory User({
    /// `user_id`, the login account.
    required String id,
    required String name,

    /// `technician_id`, which the office uses when assigning jobs ("technician #1").
    String? technicianId,
    String? email,
    String? phone,
    String? employeeCode,
    String? serviceArea,

    /// Working hours as "HH:mm", e.g. 08:00 and 17:30.
    String? workdayStart,
    String? workdayEnd,
  }) = _User;

  const User._();

  /// Placeholder used when the app starts offline with a saved token and no
  /// profile was ever cached on this phone.
  static const offlinePlaceholder = User(id: '', name: '');

  String get firstName {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return '';
    return trimmed.split(RegExp(r'\s+')).first;
  }
}
