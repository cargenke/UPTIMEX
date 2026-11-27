import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:uptimex/core/errors/failure_messages.dart';
import 'package:uptimex/core/theme/app_tokens.dart';
import 'package:uptimex/core/theme/theme_mode_provider.dart';
import 'package:uptimex/core/widgets/section_card.dart';
import 'package:uptimex/features/auth/application/auth_controller.dart';
import 'package:uptimex/l10n/app_localizations.dart';
import 'package:uptimex/router.dart';

/// Customer profile: the account, appearance and sign-out. Change password and
/// signed-in devices come in Step 4.
class CustomerProfileScreen extends ConsumerWidget {
  const CustomerProfileScreen({super.key});

  Future<bool> _confirm(BuildContext context, String title, String body, String action) async =>
      await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          title: Text(title),
          content: Text(body),
          actions: [
            TextButton(onPressed: () => Navigator.of(c).pop(false), child: Text(AppLocalizations.of(c).cancel)),
            TextButton(
              key: const Key('customer.signOut.confirm'),
              onPressed: () => Navigator.of(c).pop(true),
              child: Text(action),
            ),
          ],
        ),
      ) ??
      false;

  Future<void> _signOut(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    if (await _confirm(context, l10n.signOutConfirmTitle, l10n.customerSignOutConfirmBody, l10n.signOut)) {
      await ref.read(authControllerProvider.notifier).logout();
    }
  }

  Future<void> _signOutAll(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    if (!await _confirm(context, l10n.signOutAllConfirmTitle, l10n.customerSignOutAllBody, l10n.signOutAll)) return;
    final failure = await ref.read(authControllerProvider.notifier).logoutAll();
    if (failure != null) messenger.showSnackBar(SnackBar(content: Text(failure.message(l10n))));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final auth = ref.watch(authControllerProvider);
    final a = auth is CustomerSignedIn ? auth.account : null;
    final mode = ref.watch(themeModeProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.navProfile)),
      body: ListView(
        key: const Key('customer.profile'),
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          SectionCard(
            title: l10n.customerAccountTitle,
            icon: LucideIcons.building2,
            children: [
              InfoRow(label: l10n.fieldCompany, value: a?.company),
              InfoRow(label: l10n.fieldName, value: a?.name),
              InfoRow(label: l10n.fieldEmail, value: a?.email),
              InfoRow(label: l10n.fieldPhone, value: a?.phone),
              InfoRow(label: l10n.fieldCustomerCode, value: a?.cardCode),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(l10n.appearance, style: theme.textTheme.titleSmall),
          const SizedBox(height: AppSpacing.sm),
          SegmentedButton<ThemeMode>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(
                value: ThemeMode.system,
                icon: const Icon(LucideIcons.monitor),
                label: Text(l10n.themeSystem),
              ),
              ButtonSegment(value: ThemeMode.light, icon: const Icon(LucideIcons.sun), label: Text(l10n.themeLight)),
              ButtonSegment(value: ThemeMode.dark, icon: const Icon(LucideIcons.moon), label: Text(l10n.themeDark)),
            ],
            selected: {mode},
            onSelectionChanged: (s) => ref.read(themeModeProvider.notifier).set(s.first),
          ),
          const SizedBox(height: AppSpacing.lg),
          Card(
            child: Column(
              children: [
                ListTile(
                  key: const Key('profile.password'),
                  minTileHeight: AppSizes.minTap,
                  leading: const Icon(LucideIcons.keyRound),
                  title: Text(l10n.changePasswordTitle),
                  trailing: const Icon(LucideIcons.chevronRight, size: 20),
                  onTap: () => context.push(AppRoutes.customerPassword),
                ),
                ListTile(
                  key: const Key('profile.devices'),
                  minTileHeight: AppSizes.minTap,
                  leading: const Icon(LucideIcons.smartphone),
                  title: Text(l10n.devicesTitle),
                  trailing: const Icon(LucideIcons.chevronRight, size: 20),
                  onTap: () => context.push(AppRoutes.customerDevices),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          OutlinedButton.icon(
            key: const Key('customer.signOut'),
            style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(AppSizes.minTap)),
            onPressed: () => unawaited(_signOut(context, ref)),
            icon: const Icon(LucideIcons.logOut, size: 20),
            label: Text(l10n.signOut),
          ),
          const SizedBox(height: AppSpacing.sm),
          TextButton(
            key: const Key('customer.signOutAll'),
            onPressed: () => unawaited(_signOutAll(context, ref)),
            child: Text(l10n.signOutAll),
          ),
        ],
      ),
    );
  }
}
