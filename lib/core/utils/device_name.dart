import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// `device_name` sent on login, so the office can tell this technician's tokens
/// apart (e.g. "UptimeX · Samsung SM-A515F").
typedef DeviceNameResolver = Future<String> Function();

Future<String> resolveDeviceName() async {
  const prefix = 'UptimeX';
  try {
    final info = DeviceInfoPlugin();
    if (Platform.isAndroid) {
      final a = await info.androidInfo;
      return '$prefix · ${_cap(a.manufacturer)} ${a.model}'.trim();
    }
    if (Platform.isIOS) {
      final i = await info.iosInfo;
      return '$prefix · ${i.utsname.machine}';
    }
  } on Object {
    // Fall through to the generic name.
  }
  return '$prefix · ${Platform.operatingSystem}';
}

String _cap(String s) => s.isEmpty ? s : '${s[0].toUpperCase()}${s.substring(1)}';

final deviceNameResolverProvider = Provider<DeviceNameResolver>(
  (ref) => resolveDeviceName,
);
