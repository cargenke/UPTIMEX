import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:uptimex/core/errors/failure.dart';
import 'package:uptimex/core/errors/failure_messages.dart';
import 'package:uptimex/core/session/app_role.dart';
import 'package:uptimex/core/theme/app_tokens.dart';
import 'package:uptimex/core/theme/status_bar.dart';
import 'package:uptimex/core/theme/theme_extensions.dart';
import 'package:uptimex/core/widgets/primary_button.dart';
import 'package:uptimex/core/widgets/status_banner.dart';
import 'package:uptimex/features/auth/application/auth_controller.dart';
import 'package:uptimex/features/auth/presentation/app_wordmark.dart';
import 'package:uptimex/features/auth/presentation/forgot_password_dialog.dart';
import 'package:uptimex/l10n/app_localizations.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _passwordFocus = FocusNode();

  bool _obscure = true;
  bool _busy = false;

  /// "Remember me": chosen here, else the last choice on this phone (on by default).
  bool? _rememberChoice;

  bool get _remember => _rememberChoice ?? ref.read(loginPrefsProvider).value?.remember ?? true;

  @override
  void initState() {
    super.initState();
    // Fill in the remembered email / code once it is read, unless the user already typed.
    ref.listenManual(loginPrefsProvider, fireImmediately: true, (_, next) {
      final saved = next.value?.identifier ?? '';
      if (saved.isNotEmpty && _email.text.isEmpty) _email.text = saved;
    });
  }

  /// Chosen on this screen; until then, the last role used on this phone.
  AppRole? _chosenRole;

  AppRole get _role => _chosenRole ?? ref.read(lastRoleProvider).value ?? AppRole.customer;

  /// Form-level error (not tied to a field).
  String? _formError;

  /// Per-field errors from a 422 response.
  String? _emailServerError;
  String? _passwordServerError;

  static final _emailPattern = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy) return;
    setState(() {
      _formError = null;
      _emailServerError = null;
      _passwordServerError = null;
    });
    if (!(_formKey.currentState?.validate() ?? false)) return;

    FocusScope.of(context).unfocus();
    final role = _role;
    setState(() => _busy = true);
    final auth = ref.read(authControllerProvider.notifier);
    final failure = switch (role) {
      AppRole.technician => await auth.login(email: _email.text, password: _password.text, remember: _remember),
      AppRole.customer => await auth.loginCustomer(
        login: _email.text,
        password: _password.text,
        remember: _remember,
      ),
    };
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (failure != null) _applyFailure(failure, role, AppLocalizations.of(context));
    });
  }

  Future<void> _forgotPassword() async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context);
    final sent = await showForgotPasswordDialog(context, initialEmail: _email.text);
    if (sent == true) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.forgotPasswordSent)));
    }
  }

  void _selectRole(AppRole role) {
    if (role == _role || _busy) return;
    setState(() {
      _chosenRole = role;
      _formError = null;
      _emailServerError = null;
      _passwordServerError = null;
    });
    unawaited(ref.read(authControllerProvider.notifier).rememberRole(role));
  }

  void _applyFailure(Failure failure, AppRole role, AppLocalizations l10n) {
    final customer = role == AppRole.customer;
    switch (failure) {
      case final ValidationFailure v when v.fieldErrors.isNotEmpty:
        // The customer API calls the identifier `login`; the technician API `email`.
        _emailServerError = v.firstErrorFor(customer ? 'login' : 'email');
        _passwordServerError = v.firstErrorFor('password');
        // Field errors this form doesn't show (e.g. device_name) go in the banner.
        if (_emailServerError == null && _passwordServerError == null) {
          _formError = failure.message(l10n);
        }
      case UnauthorizedFailure(:final serverMessage):
        // The customer API's message is written for customers (CUSTOMER_API.md).
        _formError = customer ? (serverMessage ?? l10n.invalidCredentialsCustomer) : l10n.invalidCredentials;
      // Customer refusals (`account_inactive` 403, `locked` 429) say what to do.
      case ServerFailure(:final serverMessage?) when customer:
        _formError = serverMessage;
      default:
        _formError = failure.message(l10n);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final auth = ref.watch(authControllerProvider);
    final sessionExpired = auth is Unauthenticated && auth.reason == SignedOutReason.sessionExpired;
    ref
      ..watch(lastRoleProvider) // rebuild once the saved role is read
      ..watch(loginPrefsProvider); // and the saved "Remember me"
    final role = _role;
    final customer = role == AppRole.customer;

    return StatusBarStyle(
      background: theme.colorScheme.surface,
      child: Scaffold(
        backgroundColor: theme.colorScheme.surface,
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppSizes.maxFormWidth,
                ),
                child: AutofillGroup(
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const AppWordmark(),
                        const SizedBox(height: AppSpacing.xl + AppSpacing.sm),
                        if (sessionExpired && _formError == null) ...[
                          StatusBanner(
                            key: const Key('login.sessionExpiredBanner'),
                            tone: BannerTone.danger,
                            icon: LucideIcons.circleAlert,
                            title: l10n.sessionExpiredTitle,
                            detail: l10n.sessionExpiredDetail,
                          ),
                          const SizedBox(height: AppSpacing.lg),
                        ],
                        if (_formError != null) ...[
                          StatusBanner(
                            key: const Key('login.errorBanner'),
                            tone: BannerTone.danger,
                            icon: LucideIcons.circleAlert,
                            title: l10n.loginFailedTitle,
                            detail: _formError,
                          ),
                          const SizedBox(height: AppSpacing.lg),
                        ],
                        Semantics(
                          label: l10n.roleSwitchLabel,
                          container: true,
                          child: SegmentedButton<AppRole>(
                            key: const Key('login.role'),
                            showSelectedIcon: false,
                            segments: [
                              ButtonSegment(
                                value: AppRole.customer,
                                icon: const Icon(LucideIcons.building2, size: 18),
                                label: Text(l10n.roleCustomer, key: const Key('login.role.customer')),
                              ),
                              ButtonSegment(
                                value: AppRole.technician,
                                icon: const Icon(LucideIcons.wrench, size: 18),
                                label: Text(l10n.roleTechnician, key: const Key('login.role.technician')),
                              ),
                            ],
                            selected: {role},
                            onSelectionChanged: _busy ? null : (s) => _selectRole(s.first),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        Text(l10n.loginTitle, style: theme.textTheme.titleLarge),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          customer ? l10n.loginSubtitleCustomer : l10n.loginSubtitle,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: context.brandColors.mutedText,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        TextFormField(
                          key: const Key('login.email'),
                          controller: _email,
                          enabled: !_busy,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          autocorrect: false,
                          enableSuggestions: false,
                          autofillHints: const [
                            AutofillHints.username,
                            AutofillHints.email,
                          ],
                          inputFormatters: [
                            FilteringTextInputFormatter.deny(RegExp(r'\s')),
                          ],
                          decoration: InputDecoration(
                            labelText: customer ? l10n.loginIdentifierLabel : l10n.emailLabel,
                            prefixIcon: Icon(customer ? LucideIcons.userRound : LucideIcons.mail, size: 20),
                          ),
                          forceErrorText: _emailServerError,
                          onChanged: (_) {
                            if (_emailServerError != null) setState(() => _emailServerError = null);
                          },
                          validator: (v) {
                            final value = v?.trim() ?? '';
                            // Customers may sign in with their SAP customer code instead of an email.
                            if (customer) return value.isEmpty ? l10n.loginIdentifierRequired : null;
                            if (value.isEmpty) return l10n.emailRequired;
                            if (!_emailPattern.hasMatch(value)) return l10n.emailInvalid;
                            return null;
                          },
                          onFieldSubmitted: (_) => _passwordFocus.requestFocus(),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        TextFormField(
                          key: const Key('login.password'),
                          controller: _password,
                          focusNode: _passwordFocus,
                          enabled: !_busy,
                          obscureText: _obscure,
                          textInputAction: TextInputAction.done,
                          autocorrect: false,
                          enableSuggestions: false,
                          autofillHints: const [AutofillHints.password],
                          decoration: InputDecoration(
                            labelText: l10n.passwordLabel,
                            prefixIcon: const Icon(LucideIcons.lock, size: 20),
                            suffixIcon: IconButton(
                              tooltip: _obscure ? l10n.showPassword : l10n.hidePassword,
                              icon: Icon(
                                _obscure ? LucideIcons.eye : LucideIcons.eyeOff,
                                size: 20,
                              ),
                              onPressed: () => setState(() => _obscure = !_obscure),
                            ),
                          ),
                          forceErrorText: _passwordServerError,
                          onChanged: (_) {
                            if (_passwordServerError != null) setState(() => _passwordServerError = null);
                          },
                          validator: (v) => (v == null || v.isEmpty) ? l10n.passwordRequired : null,
                          onFieldSubmitted: (_) => _submit(),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        // The whole row is the tap target (gloves).
                        InkWell(
                          key: const Key('login.remember'),
                          borderRadius: BorderRadius.circular(AppRadius.input),
                          onTap: _busy ? null : () => setState(() => _rememberChoice = !_remember),
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(minHeight: AppSizes.minTap),
                            child: Row(
                              children: [
                                Checkbox(
                                  value: _remember,
                                  onChanged: _busy ? null : (v) => setState(() => _rememberChoice = v ?? true),
                                ),
                                Expanded(child: Text(l10n.rememberMe, style: theme.textTheme.bodyMedium)),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        PrimaryButton(
                          key: const Key('login.submit'),
                          label: l10n.signIn,
                          busyLabel: l10n.signingIn,
                          icon: LucideIcons.logIn,
                          busy: _busy,
                          onPressed: _submit,
                        ),
                        if (customer) ...[
                          const SizedBox(height: AppSpacing.md),
                          Center(
                            child: TextButton(
                              key: const Key('login.forgot'),
                              onPressed: _busy ? null : _forgotPassword,
                              child: Text(l10n.forgotPasswordAction),
                            ),
                          ),
                        ] else ...[
                          const SizedBox(height: AppSpacing.lg),
                          Text(
                            l10n.forgotPasswordHint,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
