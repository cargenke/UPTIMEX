import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:uptimex/core/config/app_config.dart';
import 'package:uptimex/core/network/network_monitor.dart';
import 'package:uptimex/core/storage/token_storage.dart';
import 'package:uptimex/core/theme/app_theme.dart';
import 'package:uptimex/data/local/drift_local_store.dart';
import 'package:uptimex/data/local/local_store.dart';
import 'package:uptimex/data/local/memory_local_store.dart';
import 'package:uptimex/data/sync/media_files.dart';
import 'package:uptimex/features/technician/sync/application/sync_providers.dart';
import 'package:uptimex/features/technician/sync/application/sync_service.dart';
import 'package:uptimex/l10n/app_localizations.dart';

const testConfig = AppConfig(
  flavor: Flavor.dev,
  baseUrl: 'https://api.example.test/v1',
  enableHttpLogs: false,
);

Map<String, dynamic> loadFixture(String name) =>
    jsonDecode(File('test/fixtures/$name').readAsStringSync()) as Map<String, dynamic>;

/// The phone's network, switchable in tests.
class FakeNetworkMonitor implements NetworkMonitor {
  FakeNetworkMonitor({this.online = true});

  bool online;
  final _changes = StreamController<bool>.broadcast(sync: true);

  void set({required bool online}) {
    this.online = online;
    _changes.add(online);
  }

  @override
  Future<bool> isOnline() async => online;

  @override
  Stream<bool> get changes => _changes.stream;
}

/// Local storage, network and sync set up for tests: an in-memory store (drift
/// can't run in a widget test's fake clock), a fake network, a temp photo folder,
/// no gap between requests, and a signed-in technician `u1`.
List<Override> offlineOverrides({LocalStore? store, NetworkMonitor? network, String? userKey = 'u1'}) => [
  localStoreProvider.overrideWithValue(store ?? MemoryLocalStore()),
  // The real secure storage needs the platform; no customer is signed in by default.
  customerTokenStorageProvider.overrideWithValue(InMemoryTokenStorage()),
  networkMonitorProvider.overrideWithValue(network ?? FakeNetworkMonitor()),
  mediaFilesProvider.overrideWithValue(MediaFiles(Directory.systemTemp.createTempSync('uptimex_media_'))),
  syncThrottleProvider.overrideWithValue(Duration.zero),
  currentUserKeyProvider.overrideWithValue(userKey),
];

/// Wraps [child] in the app's theme and localisations, with [offlineOverrides]
/// (pass [store] / [network] to inspect or control them).
Future<void> pumpScreen(
  WidgetTester tester,
  Widget child, {
  List<Override> overrides = const [],
  ThemeMode themeMode = ThemeMode.light,
  LocalStore? store,
  NetworkMonitor? network,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        appConfigProvider.overrideWithValue(testConfig),
        ...offlineOverrides(store: store, network: network),
        ...overrides,
      ],
      child: MaterialApp(
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: themeMode,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: child,
      ),
    ),
  );
  await tester.pump();
}

/// Scripted HTTP adapter: each request is answered by [handler] and recorded.
class FakeAdapter implements HttpClientAdapter {
  FakeAdapter(this.handler);

  final ({int status, Object? body}) Function(RequestOptions options) handler;
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    // Read the body as a real connection would; this is what drives onSendProgress.
    if (requestStream != null) await requestStream.drain<void>();
    final r = handler(options);
    return ResponseBody.fromString(
      r.body == null ? '' : jsonEncode(r.body),
      r.status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
