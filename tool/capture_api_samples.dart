// Captures real, redacted API responses into test/fixtures/real/ for Phase 2.
//
// It is READ-ONLY. It signs in, calls GET endpoints only (no start/pause/complete,
// no parts or photos changes), then signs out to revoke the token it created.
// Credentials come from environment variables and are never written to disk.
//
// PowerShell:
//   $env:UPTIMEX_EMAIL = "tech@example.com"; $env:UPTIMEX_PASSWORD = "..."
//   dart run tool/capture_api_samples.dart
//   Remove-Item Env:UPTIMEX_PASSWORD
//
// Optional: UPTIMEX_BASE_URL (default: hive-test), UPTIMEX_JOB_ID (job to fetch in
// detail; default: the first job in the active list, otherwise the history list).
//
// Review the output before committing. Redaction is key-based and best-effort.
// ignore_for_file: avoid_print

import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';

const _defaultBase = 'https://hive-test.cargen.org/api/technician/v1';
final _outDir = Directory('test/fixtures/real');

/// Keys whose string values are personal data. Matched case-insensitively,
/// as whole keys or as a suffix (e.g. `customer_phone`).
const _piiKeys = [
  'name', 'first_name', 'last_name', 'full_name', 'fullname', 'email', 'phone',
  'phone_number', 'mobile', 'telephone', 'address', 'street', 'address_line_1',
  'address_line_2', 'contact', 'contact_person', 'id_number', 'national_id', 'kra_pin',
  'serial_number', 'plate', 'registration', 'notes', 'technician_notes',
  'customer_comments', 'comments', 'description', 'instructions', 'caption',
  // Seen in real hive-test data: the job list's `customer` is a company or person
  // name string, `problem` free text embeds "On-site contact: <name> <phone>", and
  // timeline `by` is a staff member's name.
  'customer', 'problem', 'by', 'company',
  // Job conversation: the sender's name and the message text.
  'from', 'body',
];

/// Phone numbers and emails embedded anywhere in free text. Only real phone
/// shapes: international with "+" (e.g. +254 700 450538, +1 (421) 484-3192) or
/// Kenyan local 07xx/01xx. Job numbers (FSJ-202611-0002) and part codes must survive.
final _inlinePhone = RegExp(r'\+\d[\d\s()\-]{7,}\d|\b0[17]\d{8}\b');
final _inlineEmail = RegExp(r'[^\s@]+@[^\s@]+\.[^\s@]+');
const _secretKeys = ['token', 'access_token', 'plaintexttoken', 'password', 'signature'];
const _coordKeys = ['latitude', 'lat', 'longitude', 'lng', 'lon'];

Object? redact(Object? v, [String key = '']) {
  final k = key.toLowerCase();
  // Validation messages ("The email field is required.") are not personal data.
  if (k == 'errors' && v is Map) return v;
  if (v is Map) return v.map((kk, vv) => MapEntry(kk, redact(vv, '$kk')));
  if (v is List) return v.map((e) => redact(e, key)).toList();
  if (_secretKeys.contains(k) && v is String) return '<redacted-secret>';
  if (_coordKeys.contains(k) && v != null) {
    final isLat = k.startsWith('la');
    final fake = isLat ? -1.2921 : 36.8219; // Nairobi CBD, type preserved
    return v is String ? '$fake' : fake;
  }
  if (v is String && v.isNotEmpty && _piiKeys.any((p) => k == p || k.endsWith('_$p'))) {
    return '<redacted:$key>';
  }
  if (v is String && RegExp(r'^\+?254\d{9}$|^0[17]\d{8}$').hasMatch(v)) return '<redacted:phone>';
  if (v is String && RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(v)) return '<redacted:email>';
  if (v is String && !_isTimestamp(v)) {
    return v.replaceAll(_inlineEmail, '<redacted:email>').replaceAll(_inlinePhone, '<redacted:phone>');
  }
  return v;
}

bool _isTimestamp(String s) => DateTime.tryParse(s) != null;

/// `--redact-only`: re-applies [redact] to the JSON files already in the output
/// folder (no network). Redaction is idempotent.
Future<void> _redactExisting() async {
  for (final f in _outDir.listSync().whereType<File>().where((f) => f.path.endsWith('.json'))) {
    final data = jsonDecode(await f.readAsString());
    await f.writeAsString('${const JsonEncoder.withIndent('  ').convert(redact(data))}\n');
    print('  re-redacted ${f.path}');
  }
}

final _captured = <String, String>{};

Future<Response<dynamic>?> capture(Dio dio, String file, String method, String path, {Object? data}) async {
  try {
    final res = await dio.request<dynamic>(
      path,
      data: data,
      options: Options(method: method),
    );
    final body = res.data is String && (res.data as String).isEmpty ? null : res.data;
    await File('${_outDir.path}/$file').writeAsString('${const JsonEncoder.withIndent('  ').convert(redact(body))}\n');
    _captured[file] = '$method $path -> HTTP ${res.statusCode}';
    print('  saved $file  (HTTP ${res.statusCode})');
    return res;
  } on DioException catch (e) {
    print('  FAILED $method $path: ${e.type} ${e.message}');
    return null;
  }
}

/// Finds the first job id in a /jobs body, whatever the wrapper.
String? firstJobId(Object? body) {
  var list = body;
  if (list is Map) list = list['data'] ?? list['jobs'] ?? list['items'];
  if (list is Map) list = list['data'];
  if (list is List && list.isNotEmpty && list.first is Map) {
    final id = (list.first as Map)['id'];
    return id?.toString();
  }
  return null;
}

Future<void> main(List<String> args) async {
  if (args.contains('--redact-only')) {
    await _redactExisting();
    return;
  }
  final email = Platform.environment['UPTIMEX_EMAIL'];
  final password = Platform.environment['UPTIMEX_PASSWORD'];
  final base = Platform.environment['UPTIMEX_BASE_URL'] ?? _defaultBase;
  if (email == null || password == null) {
    stderr.writeln('Set UPTIMEX_EMAIL and UPTIMEX_PASSWORD first (see the header of this file).');
    exitCode = 64;
    return;
  }
  if (!base.startsWith('https://')) {
    stderr.writeln('Refusing a non-HTTPS base URL: $base');
    exitCode = 64;
    return;
  }
  _outDir.createSync(recursive: true);

  final dio = Dio(
    BaseOptions(
      baseUrl: base,
      headers: {'Accept': 'application/json'},
      connectTimeout: const Duration(seconds: 20),
      receiveTimeout: const Duration(seconds: 40),
      validateStatus: (_) => true, // record error bodies too
    ),
  );

  print('Base: $base');
  print('1. Wrong-password login (failure shape)');
  await capture(
    dio,
    'login_wrong_password.json',
    'POST',
    '/auth/login',
    data: {'email': email, 'password': '${password}__wrong', 'device_name': 'UptimeX capture script'},
  );

  print('2. Login');
  final login = await capture(
    dio,
    'login_success.json',
    'POST',
    '/auth/login',
    data: {'email': email, 'password': password, 'device_name': 'UptimeX capture script'},
  );
  final body = login?.data;
  Object? token;
  if (body is Map) {
    final inner = body['data'];
    token = body['token'] ?? (inner is Map ? inner['token'] : null);
  }
  final ok = login != null && (login.statusCode == 200 || login.statusCode == 201);
  if (!ok || token == null) {
    stderr.writeln('Login failed (HTTP ${login?.statusCode}). See test/fixtures/real/login_success.json.');
    exitCode = 1;
    return;
  }
  dio.options.headers['Authorization'] = 'Bearer $token';

  try {
    print('3. Profile and summary');
    await capture(dio, 'me.json', 'GET', '/me');
    await capture(dio, 'summary.json', 'GET', '/summary');

    print('4. Job lists');
    final active = await capture(dio, 'jobs_active.json', 'GET', '/jobs?filter=active');
    final history = await capture(dio, 'jobs_history.json', 'GET', '/jobs?filter=history');
    // Shows whether /jobs is paginated (open question 11).
    await capture(dio, 'jobs_history_page2.json', 'GET', '/jobs?filter=history&page=2');

    final jobId = Platform.environment['UPTIMEX_JOB_ID'] ?? firstJobId(active?.data) ?? firstJobId(history?.data);
    if (jobId == null) {
      print('  No jobs found for this technician; skipping job detail and catalogue.');
    } else {
      print('5. Job detail and parts catalogue (job $jobId)');
      await capture(dio, 'job_detail.json', 'GET', '/jobs/$jobId');
      await capture(dio, 'parts_catalogue_empty_q.json', 'GET', '/jobs/$jobId/parts/catalogue?q=');
      await capture(dio, 'parts_catalogue_q_filter.json', 'GET', '/jobs/$jobId/parts/catalogue?q=filter');
      await capture(dio, 'job_not_found_404.json', 'GET', '/jobs/999999999');
    }
  } finally {
    print('6. Logout (revokes the capture token)');
    await capture(dio, 'logout.json', 'POST', '/auth/logout');
  }

  print('\nDone. ${_captured.length} files in ${_outDir.path}. Review them for personal data before committing.');
}
