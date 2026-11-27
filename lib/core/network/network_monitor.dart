import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Whether the phone has a network (Wi-Fi, mobile data, ...). Having a network
/// doesn't mean the server is reachable: see [reachabilityProvider].
abstract interface class NetworkMonitor {
  Future<bool> isOnline();
  Stream<bool> get changes;
}

class ConnectivityNetworkMonitor implements NetworkMonitor {
  ConnectivityNetworkMonitor([Connectivity? connectivity]) : _c = connectivity ?? Connectivity();

  final Connectivity _c;

  static bool _online(List<ConnectivityResult> r) => r.any((x) => x != ConnectivityResult.none);

  @override
  Future<bool> isOnline() async {
    try {
      return _online(await _c.checkConnectivity());
    } on Object {
      return true; // unknown: let the request decide
    }
  }

  @override
  Stream<bool> get changes => _c.onConnectivityChanged.map(_online).distinct();
}

final networkMonitorProvider = Provider<NetworkMonitor>((ref) => ConnectivityNetworkMonitor());

/// The phone's network state, starting with the current value.
final deviceOnlineProvider = StreamProvider<bool>((ref) async* {
  final monitor = ref.watch(networkMonitorProvider);
  yield await monitor.isOnline();
  yield* monitor.changes;
});

/// Whether the last request reached the server: true after any response
/// (even an error status), false after a connection error or timeout, null
/// before the first request.
class ReachabilityController extends Notifier<bool?> {
  @override
  bool? build() => null;

  void report({required bool reachable}) {
    if (state != reachable) state = reachable;
  }
}

final reachabilityProvider = NotifierProvider<ReachabilityController, bool?>(ReachabilityController.new);

/// Feeds [reachabilityProvider] from every request.
class ReachabilityInterceptor extends Interceptor {
  ReachabilityInterceptor(this._report);

  final void Function({required bool reachable}) _report;

  @override
  void onResponse(Response<dynamic> response, ResponseInterceptorHandler handler) {
    _report(reachable: true);
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final unreachable = switch (err.type) {
      DioExceptionType.connectionError ||
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout => true,
      DioExceptionType.unknown => err.response == null,
      _ => false,
    };
    _report(reachable: !unreachable);
    handler.next(err);
  }
}
