import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uptimex/data/local/drift_local_store.dart';

/// Light / dark / system, switchable in Profile and kept on the phone.
/// (SharedPreferences is deliberately not used; it lives in the local database.)
class ThemeModeController extends Notifier<ThemeMode> {
  static const _key = 'theme_mode';

  @override
  ThemeMode build() {
    unawaited(Future.microtask(_load));
    return ThemeMode.system;
  }

  Future<void> _load() async {
    try {
      final saved = await ref.read(localStoreProvider).readSetting(_key);
      final mode = ThemeMode.values.where((m) => m.name == saved).firstOrNull;
      if (mode != null && ref.mounted) state = mode;
    } on Object {
      // Stay on system.
    }
  }

  void set(ThemeMode mode) {
    state = mode;
    unawaited(ref.read(localStoreProvider).writeSetting(_key, mode.name).catchError((Object _) {}));
  }
}

final themeModeProvider = NotifierProvider<ThemeModeController, ThemeMode>(
  ThemeModeController.new,
);
