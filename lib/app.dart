import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uptimex/background_sync.dart';
import 'package:uptimex/core/theme/app_theme.dart';
import 'package:uptimex/core/theme/theme_mode_provider.dart';
import 'package:uptimex/features/technician/sync/application/sync_service.dart';
import 'package:uptimex/l10n/app_localizations.dart';
import 'package:uptimex/router.dart';

class UptimeXApp extends ConsumerWidget {
  const UptimeXApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref
      // Replays the offline queue on sign-in, reconnect, resume and every minute.
      ..watch(syncTriggersProvider)
      // Background sync only while a technician is signed in.
      ..watch(backgroundSyncForRoleProvider);
    return MaterialApp.router(
      onGenerateTitle: (ctx) => AppLocalizations.of(ctx).appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ref.watch(themeModeProvider),
      routerConfig: ref.watch(routerProvider),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      // English first. Swahili (sw) is added later with app_sw.arb.
      supportedLocales: AppLocalizations.supportedLocales,
    );
  }
}
