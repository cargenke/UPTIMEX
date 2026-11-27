import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uptimex/core/config/app_config.dart';
import 'package:uptimex/core/network/interceptors.dart';
import 'package:uptimex/core/network/network_monitor.dart';
import 'package:uptimex/core/storage/token_storage.dart';

/// Accept header for protected photo, signature and file downloads.
const kAcceptImage = 'image/*, */*';

/// Session events raised by the network layer. Auth listens to them. This
/// stream breaks the Dio → auth → repository → Dio dependency cycle.
enum SessionEvent { unauthorized }

final sessionEventsProvider = Provider<StreamController<SessionEvent>>((ref) {
  final controller = StreamController<SessionEvent>.broadcast();
  ref.onDispose(controller.close);
  return controller;
});

/// One client per role: [baseUrl] picks the API (default: the technician API) and
/// [tokenStorage] is that role's token, so a client never sends the other role's token.
Dio createDio({
  required AppConfig config,
  required TokenStorage tokenStorage,
  required void Function() onUnauthorized,
  String? baseUrl,
  HttpClientAdapter? adapter,
  void Function({required bool reachable})? onReachability,
}) {
  final dio = Dio(
    BaseOptions(
      baseUrl: baseUrl ?? config.baseUrl,
      connectTimeout: config.connectTimeout,
      receiveTimeout: config.receiveTimeout,
      sendTimeout: config.receiveTimeout,
      headers: {'Accept': 'application/json'},
      // Non-2xx responses throw DioException and are mapped by error_mapper.dart.
      validateStatus: (s) => s != null && s >= 200 && s < 300,
    ),
  );
  if (adapter != null) dio.httpClientAdapter = adapter;

  dio.interceptors.addAll([
    if (onReachability != null) ReachabilityInterceptor(onReachability),
    AuthInterceptor(tokenStorage: tokenStorage, onUnauthorized: onUnauthorized),
    RetryInterceptor(dio: dio),
    // Logging only ever runs in debug builds, whatever the flavor says.
    if (kDebugMode && config.enableHttpLogs) RedactingLogInterceptor(),
  ]);
  return dio;
}

/// The technician API client (`/api/technician/v1`).
final dioProvider = Provider<Dio>((ref) {
  final events = ref.watch(sessionEventsProvider);
  final dio = createDio(
    config: ref.watch(appConfigProvider),
    tokenStorage: ref.watch(tokenStorageProvider),
    onUnauthorized: () {
      if (!events.isClosed) events.add(SessionEvent.unauthorized);
    },
    onReachability: ({required reachable}) => ref.read(reachabilityProvider.notifier).report(reachable: reachable),
  );
  ref.onDispose(dio.close);
  return dio;
});

/// The customer API client (`/api/customer/v1`), with the customer token only.
final customerDioProvider = Provider<Dio>((ref) {
  final events = ref.watch(sessionEventsProvider);
  final config = ref.watch(appConfigProvider);
  final dio = createDio(
    config: config,
    baseUrl: config.customerBaseUrl,
    tokenStorage: ref.watch(customerTokenStorageProvider),
    onUnauthorized: () {
      if (!events.isClosed) events.add(SessionEvent.unauthorized);
    },
    onReachability: ({required reachable}) => ref.read(reachabilityProvider.notifier).report(reachable: reachable),
  );
  ref.onDispose(dio.close);
  return dio;
});
