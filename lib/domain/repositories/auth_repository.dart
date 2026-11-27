import 'package:uptimex/core/errors/result.dart';
import 'package:uptimex/domain/entities/user.dart';

abstract interface class AuthRepository {
  /// True if a token is saved on this device.
  Future<bool> hasToken();

  /// Signs in and stores the token. Returns the user (from the login response
  /// or a follow-up GET /me).
  Future<Result<User>> login({required String email, required String password});

  /// GET /me with the stored token.
  Future<Result<User>> me();

  /// Revokes this device's token (best effort) and always clears it locally.
  Future<void> logout();

  /// Revokes all of this technician's tokens, then clears this device's token.
  Future<Result<void>> logoutAll();

  /// Clears the local token without calling the server (e.g. after a 401).
  Future<void> clearLocalSession();

  /// The last profile seen on this phone, for starting offline. Null if none.
  Future<User?> cachedUser();
}
