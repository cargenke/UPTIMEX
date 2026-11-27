import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:uptimex/core/config/app_config.dart';
import 'package:uptimex/core/errors/failure_messages.dart';
import 'package:uptimex/core/theme/app_images.dart';
import 'package:uptimex/core/theme/app_tokens.dart';
import 'package:uptimex/core/theme/theme_extensions.dart';
import 'package:uptimex/core/theme/theme_mode_provider.dart';
import 'package:uptimex/core/utils/insets.dart';
import 'package:uptimex/core/widgets/photo_header.dart';
import 'package:uptimex/data/sync/image_disk_cache.dart';
import 'package:uptimex/features/auth/application/auth_controller.dart';
import 'package:uptimex/features/technician/photos/application/photo_stamp.dart';
import 'package:uptimex/features/technician/sync/application/sync_providers.dart';
import 'package:uptimex/features/technician/sync/application/sync_service.dart';
import 'package:uptimex/l10n/app_localizations.dart';
import 'package:uptimex/router.dart';

final _packageInfoProvider = FutureProvider<PackageInfo>(
  (ref) => PackageInfo.fromPlatform(),
);

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  /// The usual confirmation, or, with unsent work on the phone, a warning that
  /// signing out deletes it.
  Future<bool> _confirmSignOut(BuildContext context, WidgetRef ref, String title, String body, String action) async {
    final l10n = AppLocalizations.of(context);
    final unsent = await ref.read(syncEngineProvider).unsentCount();
    if (!context.mounted) return false;
    return unsent == 0
        ? _confirm(context, title, body, action)
        : _confirm(context, l10n.signOutUnsentTitle, l10n.signOutUnsentBody(unsent), l10n.signOutAnyway);
  }

  Future<bool> _confirm(
    BuildContext context,
    String title,
    String body,
    String action,
  ) async {
    final l10n = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(action),
          ),
        ],
      ),
    );
    return ok ?? false;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final auth = ref.watch(authControllerProvider);
    final user = auth is Authenticated ? auth.user : null;
    final mode = ref.watch(themeModeProvider);
    final config = ref.watch(appConfigProvider);
    final info = ref.watch(_packageInfoProvider).value;
    final muted = context.brandColors.mutedText;

    Widget section(String title) => Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.xl,
        AppSpacing.lg,
        AppSpacing.sm,
      ),
      child: Text(
        title,
        style: theme.textTheme.titleSmall?.copyWith(color: muted),
      ),
    );

    return Scaffold(
      body: PageBackground(
        child: ListView(
          padding: const EdgeInsets.only(bottom: AppSpacing.xl).withSafeBottom(context),
          children: [
            // Service-vehicle photo, faded into the page; Back and the title sit on the light side.
            PhotoHeader(
              image: AppImages.profileHeader,
              tone: PhotoHeaderTone.light,
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(AppSpacing.xs, AppSpacing.md, AppSpacing.lg, AppSpacing.xl * 2),
                  child: Row(
                    children: [
                      const BackButton(),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: Semantics(
                          header: true,
                          child: Text(
                            l10n.profileTitle,
                            style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (user != null)
              ListTile(
                leading: const Icon(LucideIcons.user),
                title: Text(user.name.isEmpty ? (user.email ?? '') : user.name),
                subtitle: Text(
                  [
                    user.email,
                    if (user.employeeCode != null) '#${user.employeeCode}',
                    user.serviceArea,
                    if (user.workdayStart != null && user.workdayEnd != null) '${user.workdayStart}–${user.workdayEnd}',
                  ].whereType<String>().join(' · '),
                ),
              ),
            section(l10n.appearance),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: SegmentedButton<ThemeMode>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(
                    value: ThemeMode.system,
                    icon: const Icon(LucideIcons.monitor),
                    label: Text(l10n.themeSystem),
                  ),
                  ButtonSegment(
                    value: ThemeMode.light,
                    icon: const Icon(LucideIcons.sun),
                    label: Text(l10n.themeLight),
                  ),
                  ButtonSegment(
                    value: ThemeMode.dark,
                    icon: const Icon(LucideIcons.moon),
                    label: Text(l10n.themeDark),
                  ),
                ],
                selected: {mode},
                onSelectionChanged: (s) => ref.read(themeModeProvider.notifier).set(s.first),
              ),
            ),
            SwitchListTile(
              key: const Key('profile.photoStamp'),
              secondary: const Icon(LucideIcons.stamp),
              title: Text(l10n.photoStampTitle),
              subtitle: Text(l10n.photoStampDetail),
              value: ref.watch(photoStampProvider),
              onChanged: (v) => ref.read(photoStampProvider.notifier).set(enabled: v),
            ),
            section(l10n.account),
            ListTile(
              key: const Key('profile.sync'),
              leading: const Icon(LucideIcons.refreshCw),
              title: Text(l10n.syncTitle),
              subtitle: Text(l10n.syncWaitingCount(ref.watch(syncStatusProvider).unsent)),
              trailing: const Icon(LucideIcons.chevronRight),
              onTap: () => context.push(AppRoutes.sync),
            ),
            ListTile(
              key: const Key('profile.signOut'),
              leading: const Icon(LucideIcons.logOut),
              title: Text(l10n.signOut),
              onTap: () async {
                if (!await _confirmSignOut(
                  context,
                  ref,
                  l10n.signOutConfirmTitle,
                  l10n.signOutConfirmBody,
                  l10n.signOut,
                )) {
                  return;
                }
                // Explicit sign-out: this technician's data leaves the phone (shared phones).
                await ref.read(syncEngineProvider).wipe();
                ref.read(imageDiskCacheProvider)?.clear();
                await ref.read(authControllerProvider.notifier).logout();
              },
            ),
            ListTile(
              leading: const Icon(LucideIcons.logOut),
              title: Text(l10n.signOutAll),
              onTap: () async {
                if (!await _confirmSignOut(
                  context,
                  ref,
                  l10n.signOutAllConfirmTitle,
                  l10n.signOutAllConfirmBody,
                  l10n.signOutAll,
                )) {
                  return;
                }
                final user = ref.read(currentUserKeyProvider);
                final engine = ref.read(syncEngineProvider);
                final images = ref.read(imageDiskCacheProvider);
                final failure = await ref.read(authControllerProvider.notifier).logoutAll();
                // Only wipe once the server confirmed (it needs a connection).
                if (failure == null) {
                  await engine.wipe(user);
                  images?.clear();
                }
                if (failure != null && context.mounted) {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text(failure.message(l10n))));
                }
              },
            ),
            section(l10n.about),
            ListTile(
              leading: const Icon(LucideIcons.info),
              title: Text(l10n.storeTitle),
              subtitle: Text(
                [
                  l10n.tagline,
                  if (info != null) l10n.version('${info.version} (${info.buildNumber})'),
                  if (!config.isProd) l10n.environment(config.flavor.name),
                ].join('\n'),
              ),
              isThreeLine: true,
            ),
          ],
        ),
      ),
    );
  }
}
