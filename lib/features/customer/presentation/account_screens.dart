import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:uptimex/core/errors/failure.dart';
import 'package:uptimex/core/errors/failure_messages.dart';
import 'package:uptimex/core/errors/result.dart';
import 'package:uptimex/core/state/cached_then_fresh.dart';
import 'package:uptimex/core/theme/app_tokens.dart';
import 'package:uptimex/core/theme/theme_extensions.dart';
import 'package:uptimex/core/utils/formatters.dart';
import 'package:uptimex/core/utils/insets.dart';
import 'package:uptimex/core/widgets/empty_state.dart';
import 'package:uptimex/core/widgets/error_view.dart';
import 'package:uptimex/core/widgets/primary_button.dart';
import 'package:uptimex/core/widgets/status_banner.dart';
import 'package:uptimex/features/customer/application/customer_providers.dart';
import 'package:uptimex/features/customer/data/customer_api.dart';
import 'package:uptimex/features/customer/domain/customer_models.dart';
import 'package:uptimex/l10n/app_localizations.dart';
import 'package:uptimex/router.dart';

/// The server's password rules (PUT /me/password): 10+ characters with upper and
/// lower case letters and a number, different from the current one.
@immutable
class PasswordRules {
  const PasswordRules(this.password, this.current);

  final String password;
  final String current;

  bool get length => password.length >= 10;
  bool get upper => password.contains(RegExp('[A-Z]'));
  bool get lower => password.contains(RegExp('[a-z]'));
  bool get number => password.contains(RegExp('[0-9]'));
  bool get different => password.isNotEmpty && password != current;
  bool get allMet => length && upper && lower && number && different;
}

/// Change password. Other devices are signed out; this one stays in.
class ChangePasswordScreen extends ConsumerStatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  ConsumerState<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends ConsumerState<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _obscure = true;
  bool _busy = false;
  String? _error;
  Map<String, String> _fieldErrors = const {};

  @override
  void dispose() {
    for (final c in [_current, _password, _confirm]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save(AppLocalizations l10n) async {
    setState(() {
      _error = null;
      _fieldErrors = const {};
    });
    if (!(_formKey.currentState?.validate() ?? false) || _busy) return;
    setState(() => _busy = true);
    final r = await ref
        .read(customerApiProvider)
        .changePassword(current: _current.text, password: _password.text, confirmation: _confirm.text);
    if (!mounted) return;
    switch (r) {
      case Ok(:final value):
        final messenger = ScaffoldMessenger.of(context);
        // Opened from Profile normally; from a link there may be nothing to go back to.
        if (Navigator.of(context).canPop()) {
          Navigator.of(context).pop();
        } else {
          context.go(AppRoutes.customerProfile);
        }
        messenger.showSnackBar(SnackBar(content: Text(value ?? l10n.pwChanged)));
      case Err(:final failure):
        setState(() {
          _busy = false;
          if (failure is ValidationFailure && failure.fieldErrors.isNotEmpty) {
            _fieldErrors = {for (final e in failure.fieldErrors.entries) e.key: e.value.first};
          } else {
            _error = failure.serverMessage ?? failure.message(l10n);
          }
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final online = ref.watch(customerOnlineProvider);
    final rules = PasswordRules(_password.text, _current.text);
    final enabled = !_busy;
    InputDecoration deco(String label, String key) => InputDecoration(
      labelText: label,
      errorText: _fieldErrors[key],
      errorMaxLines: 3,
      suffixIcon: IconButton(
        tooltip: _obscure ? l10n.showPassword : l10n.hidePassword,
        icon: Icon(_obscure ? LucideIcons.eye : LucideIcons.eyeOff, size: 20),
        onPressed: () => setState(() => _obscure = !_obscure),
      ),
    );
    Widget rule(String text, {required bool met}) => MergeSemantics(
      child: Row(
        children: [
          Icon(
            met ? LucideIcons.circleCheck : LucideIcons.circle,
            size: 18,
            color: met ? context.statusColors.completed.foreground : context.brandColors.mutedText,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(child: Text(text, style: theme.textTheme.bodyMedium)),
        ],
      ),
    );
    return Scaffold(
      appBar: AppBar(title: Text(l10n.changePasswordTitle)),
      body: Form(
        key: _formKey,
        child: AutofillGroup(
          child: ListView(
            key: const Key('password.body'),
            padding: const EdgeInsets.all(AppSpacing.lg).withSafeBottom(context),
            children: [
              if (_error != null) ...[
                StatusBanner(
                  key: const Key('password.error'),
                  tone: BannerTone.danger,
                  icon: LucideIcons.circleAlert,
                  title: _error!,
                ),
                const SizedBox(height: AppSpacing.md),
              ],
              TextFormField(
                key: const Key('password.current'),
                controller: _current,
                enabled: enabled,
                obscureText: _obscure,
                autofillHints: const [AutofillHints.password],
                decoration: deco(l10n.currentPasswordLabel, 'current_password'),
                onChanged: (_) => setState(() {}),
                validator: (v) => (v ?? '').isEmpty ? l10n.passwordRequired : null,
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                key: const Key('password.new'),
                controller: _password,
                enabled: enabled,
                obscureText: _obscure,
                autofillHints: const [AutofillHints.newPassword],
                decoration: deco(l10n.newPasswordLabel, 'password'),
                onChanged: (_) => setState(() {}),
                validator: (_) => rules.allMet ? null : l10n.pwRulesNotMet,
              ),
              const SizedBox(height: AppSpacing.sm),
              rule(l10n.pwRuleLength, met: rules.length),
              rule(l10n.pwRuleUpper, met: rules.upper),
              rule(l10n.pwRuleLower, met: rules.lower),
              rule(l10n.pwRuleNumber, met: rules.number),
              rule(l10n.pwRuleDifferent, met: rules.different),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                key: const Key('password.confirm'),
                controller: _confirm,
                enabled: enabled,
                obscureText: _obscure,
                autofillHints: const [AutofillHints.newPassword],
                decoration: deco(l10n.confirmPasswordLabel, 'password_confirmation'),
                validator: (v) => v == _password.text ? null : l10n.pwMismatch,
              ),
              const SizedBox(height: AppSpacing.xl),
              PrimaryButton(
                key: const Key('password.save'),
                label: l10n.changePasswordTitle,
                busyLabel: l10n.requestSending,
                icon: LucideIcons.keyRound,
                busy: _busy,
                onPressed: online ? () => unawaited(_save(l10n)) : null,
              ),
              if (!online) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(l10n.offlineSendDisabled, textAlign: TextAlign.center, style: theme.textTheme.bodySmall),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

final FutureProvider<List<CustomerDevice>> customerDevicesProvider = FutureProvider.autoDispose(
  (ref) async => unwrapResult(await ref.watch(customerApiProvider).devices()),
);

/// Where this login is signed in. The API can't sign out one device, so the hint
/// points to "Sign out on all devices".
class DevicesScreen extends ConsumerWidget {
  const DevicesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final muted = context.brandColors.mutedText;
    final devices = ref.watch(customerDevicesProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.devicesTitle)),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(customerDevicesProvider.future),
        child: ListView(
          key: const Key('devices.body'),
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(AppSpacing.lg).withSafeBottom(context),
          children: [
            ...switch (devices) {
              AsyncValue(value: final list?) when list.isEmpty => [
                EmptyState(icon: LucideIcons.smartphone, title: l10n.devicesEmpty),
              ],
              AsyncValue(value: final list?) => [
                for (final d in list)
                  Card(
                    key: Key('device.${d.id}'),
                    child: ListTile(
                      leading: Icon(d.thisDevice ? LucideIcons.smartphoneNfc : LucideIcons.smartphone),
                      title: Text(d.name),
                      subtitle: Text(
                        [
                          if (d.thisDevice) l10n.deviceThis,
                          if (d.lastUsedAt case final u?)
                            l10n.deviceLastUsed('${AppFormat.shortDate(u)}, ${AppFormat.time(u)}')
                          else
                            l10n.deviceNotUsed,
                          if (d.expiresAt case final e?) l10n.deviceUntil(AppFormat.shortDate(e)),
                        ].join(' · '),
                      ),
                    ),
                  ),
              ],
              AsyncValue(error: final e?) => [
                ErrorView(error: e, onRetry: () => ref.invalidate(customerDevicesProvider)),
              ],
              _ => const [Center(child: CircularProgressIndicator())],
            },
            const SizedBox(height: AppSpacing.lg),
            Text(l10n.devicesSignOutHint, style: theme.textTheme.bodySmall?.copyWith(color: muted)),
          ],
        ),
      ),
    );
  }
}
