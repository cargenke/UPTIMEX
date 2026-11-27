import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum Flavor {
  dev,
  staging,
  prod;

  static Flavor parse(String value) => switch (value.toLowerCase()) {
    'prod' || 'production' => Flavor.prod,
    'staging' || 'stg' => Flavor.staging,
    _ => Flavor.dev,
  };
}

/// Build-time configuration, supplied with
/// `--dart-define-from-file=env/<flavor>.json` (see README).
@immutable
class AppConfig {
  const AppConfig({
    required this.flavor,
    required this.baseUrl,
    required this.enableHttpLogs,
    this._customerBaseUrl,
    this.connectTimeout = const Duration(seconds: 15),
    this.receiveTimeout = const Duration(seconds: 30),
  });

  factory AppConfig.fromEnvironment() {
    const flavor = String.fromEnvironment('FLAVOR', defaultValue: 'dev');
    const baseUrl = String.fromEnvironment(
      'BASE_URL',
      defaultValue: 'https://hive-test.cargen.org/api/technician/v1',
    );
    const logs = String.fromEnvironment(
      'ENABLE_HTTP_LOGS',
      defaultValue: 'true',
    );
    const customer = String.fromEnvironment('CUSTOMER_BASE_URL');
    return AppConfig(
      flavor: Flavor.parse(flavor),
      baseUrl: baseUrl,
      customerBaseUrl: customer.isEmpty ? null : customer,
      enableHttpLogs: logs == 'true',
    )..validate();
  }

  final Flavor flavor;

  /// The technician API, e.g. `https://hive-test.cargen.org/api/technician/v1`.
  final String baseUrl;

  final String? _customerBaseUrl;

  /// The customer API. Defaults to the same server as [baseUrl]
  /// (`.../api/technician/v1` -> `.../api/customer/v1`).
  String get customerBaseUrl => _customerBaseUrl ?? deriveCustomerBaseUrl(baseUrl);

  static String deriveCustomerBaseUrl(String technicianBaseUrl) {
    final derived = technicianBaseUrl.replaceFirst(RegExp(r'/technician/v1/?$'), '/customer/v1');
    if (derived != technicianBaseUrl) return derived;
    final uri = Uri.parse(technicianBaseUrl);
    return uri.replace(path: '/api/customer/v1').toString();
  }

  /// HTTP logs are only ever printed in debug builds, even when this is true.
  final bool enableHttpLogs;
  final Duration connectTimeout;
  final Duration receiveTimeout;

  bool get isProd => flavor == Flavor.prod;

  /// Fails fast on configuration that must never ship. Both APIs are checked.
  void validate() {
    for (final (name, url) in [('BASE_URL', baseUrl), ('CUSTOMER_BASE_URL', customerBaseUrl)]) {
      final uri = Uri.tryParse(url);
      if (uri == null || !uri.hasAuthority) {
        throw StateError('$name is not a valid URL: $url');
      }
      if (uri.scheme != 'https') {
        throw StateError('$name must use HTTPS: $url');
      }
      if (isProd && uri.host.contains('hive-test')) {
        throw StateError(
          'A prod build must not point at the test server ($url).',
        );
      }
    }
  }
}

/// Overridden in `main.dart` (and in tests).
final appConfigProvider = Provider<AppConfig>(
  (ref) => throw UnimplementedError('appConfigProvider must be overridden'),
);
