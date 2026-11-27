/// Defensive JSON readers. The API response schemas are not confirmed yet, so
/// every DTO parses through these helpers: wrong types and missing fields turn
/// into null and never crash the app.
library;

String? asString(Object? v) => switch (v) {
  null => null,
  final String s => s.trim().isEmpty ? null : s,
  final num n => n.toString(),
  final bool b => b.toString(),
  _ => null,
};

/// For IDs, which may arrive as int or string. Always kept as a string.
String asId(Object? v) => asString(v) ?? '';

int? asInt(Object? v) => switch (v) {
  null => null,
  final int i => i,
  final double d => d.round(),
  final String s => int.tryParse(s.trim()) ?? double.tryParse(s.trim())?.round(),
  _ => null,
};

double? asDouble(Object? v) => switch (v) {
  null => null,
  final num n => n.toDouble(),
  final String s => double.tryParse(s.trim()),
  _ => null,
};

bool? asBool(Object? v) => switch (v) {
  null => null,
  final bool b => b,
  final num n => n != 0,
  final String s => switch (s.trim().toLowerCase()) {
    'true' || '1' || 'yes' => true,
    'false' || '0' || 'no' => false,
    _ => null,
  },
  _ => null,
};

/// Parses ISO-8601 (and "yyyy-MM-dd HH:mm:ss"). Times without a zone are
/// treated as local (East Africa Time). TODO(verify) the server's time zone format.
DateTime? asDateTime(Object? v) {
  final s = asString(v);
  if (s == null) return null;
  return DateTime.tryParse(s)?.toLocal() ?? DateTime.tryParse(s.replaceFirst(' ', 'T'))?.toLocal();
}

Map<String, dynamic>? asMap(Object? v) => v is Map ? v.map((k, dynamic val) => MapEntry('$k', val)) : null;

List<Map<String, dynamic>> asMapList(Object? v) =>
    v is List ? v.map(asMap).whereType<Map<String, dynamic>>().toList() : const [];

/// Laravel resources often wrap payloads in `{ "data": ... }`. Returns the inner
/// value when that wrapper is present, otherwise the body unchanged. TODO(verify)
Object? unwrapData(Object? body) {
  if (body is Map && body.containsKey('data')) {
    final inner = body['data'];
    if (inner is Map || inner is List) return inner;
  }
  return body;
}

/// Reads the first non-null value among [keys] (for field-name variants such as
/// `token` / `access_token`).
Object? readFirst(Map<dynamic, dynamic> json, List<String> keys) {
  for (final k in keys) {
    final v = json[k];
    if (v != null) return v;
  }
  return null;
}
