import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Holds one API's bearer token. Tokens are only ever stored here, in the
/// platform keystore or keychain. They never go in SharedPreferences, drift or logs.
/// Each role has its own storage ([tokenStorageProvider] for the technician API,
/// [customerTokenStorageProvider] for the customer API), so a client can only ever
/// send its own role's token.
abstract interface class TokenStorage {
  Future<String?> read();
  Future<void> write(String token);
  Future<void> clear();
}

class SecureTokenStorage implements TokenStorage {
  SecureTokenStorage([FlutterSecureStorage? storage, this._key = technicianKey])
    : _storage =
          storage ??
          const FlutterSecureStorage(
            // first_unlock lets background sync read the token while the phone is
            // locked; "this device" keeps it out of backups and phone-to-phone transfers.
            iOptions: IOSOptions(
              accessibility: KeychainAccessibility.first_unlock_this_device,
            ),
          );

  /// Unchanged from before the customer role, so technicians stay signed in after the update.
  static const technicianKey = 'uptimex.auth_token';
  static const customerKey = 'uptimex.customer_token';

  final String _key;
  final FlutterSecureStorage _storage;

  // The interceptor reads the token on every request, so it is cached in memory.
  String? _cached;
  bool _loaded = false;

  @override
  Future<String?> read() async {
    if (_loaded) return _cached;
    _cached = await _storage.read(key: _key);
    _loaded = true;
    // Tokens saved by older versions used plain first_unlock (the plugin still finds
    // them). Saving once moves them to this-device-only.
    final token = _cached;
    if (token != null) {
      try {
        await _storage.write(key: _key, value: token);
      } on Object {
        // Best effort: the token still works where it is.
      }
    }
    return _cached;
  }

  @override
  Future<void> write(String token) async {
    await _storage.write(key: _key, value: token);
    _cached = token;
    _loaded = true;
  }

  @override
  Future<void> clear() async {
    await _storage.delete(key: _key);
    _cached = null;
    _loaded = true;
  }
}

/// In-memory implementation for tests.
class InMemoryTokenStorage implements TokenStorage {
  InMemoryTokenStorage([this._token]);
  String? _token;

  @override
  Future<String?> read() async => _token;

  @override
  Future<void> write(String token) async => _token = token;

  @override
  Future<void> clear() async => _token = null;
}

/// The technician API token.
final tokenStorageProvider = Provider<TokenStorage>(
  (ref) => SecureTokenStorage(),
);

/// The customer API token (`cus_...`).
final customerTokenStorageProvider = Provider<TokenStorage>(
  (ref) => SecureTokenStorage(null, SecureTokenStorage.customerKey),
);
