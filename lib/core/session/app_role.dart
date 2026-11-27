/// Who is using the app. One account at a time: each role has its own API,
/// token, router shell and features (MASTER_PROMPT_v6, ROLES AND SIGN-IN).
enum AppRole {
  /// Car & General field technician: `/api/technician/v1`, offline-first.
  technician,

  /// A customer portal login: `/api/customer/v1`, online with a read-only cache.
  customer;

  /// Stored value for the "last chosen role" preference.
  String get storageValue => name;

  static AppRole? parse(String? raw) => switch (raw) {
    'technician' => AppRole.technician,
    'customer' => AppRole.customer,
    _ => null,
  };
}
