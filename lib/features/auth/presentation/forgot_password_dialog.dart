import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uptimex/core/errors/failure.dart';
import 'package:uptimex/core/errors/failure_messages.dart';
import 'package:uptimex/features/customer/data/customer_session_repository.dart';
import 'package:uptimex/l10n/app_localizations.dart';

/// Customer forgot-password: asks for the email and requests the portal's reset
/// link. Returns true when the request was sent. Technicians have no such endpoint.
Future<bool?> showForgotPasswordDialog(BuildContext context, {String? initialEmail}) => showDialog<bool>(
  context: context,
  builder: (_) => _ForgotPasswordDialog(initialEmail: initialEmail),
);

class _ForgotPasswordDialog extends ConsumerStatefulWidget {
  const _ForgotPasswordDialog({this.initialEmail});

  final String? initialEmail;

  @override
  ConsumerState<_ForgotPasswordDialog> createState() => _ForgotPasswordDialogState();
}

class _ForgotPasswordDialogState extends ConsumerState<_ForgotPasswordDialog> {
  static final _emailPattern = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

  final _formKey = GlobalKey<FormState>();
  late final _email = TextEditingController(
    // A customer code typed on the login screen isn't an email: start blank then.
    text: _emailPattern.hasMatch(widget.initialEmail?.trim() ?? '') ? widget.initialEmail!.trim() : '',
  );
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_busy || !(_formKey.currentState?.validate() ?? false)) return;
    final l10n = AppLocalizations.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    final result = await ref.read(customerSessionRepositoryProvider).forgotPassword(_email.text);
    if (!mounted) return;
    final failure = result.failureOrNull;
    if (failure == null) {
      Navigator.of(context).pop(true);
      return;
    }
    setState(() {
      _busy = false;
      _error = switch (failure) {
        ValidationFailure(:final serverMessage) => failure.firstErrorFor('email') ?? serverMessage,
        ServerFailure(:final serverMessage?) => serverMessage,
        _ => failure.message(l10n),
      };
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      // Keyboard up in landscape, or large text: scroll instead of overflowing.
      scrollable: true,
      key: const Key('forgot.dialog'),
      title: Text(l10n.forgotPasswordTitle),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.forgotPasswordBody),
            const SizedBox(height: 16),
            TextFormField(
              key: const Key('forgot.email'),
              controller: _email,
              enabled: !_busy,
              autofocus: true,
              keyboardType: TextInputType.emailAddress,
              autocorrect: false,
              inputFormatters: [FilteringTextInputFormatter.deny(RegExp(r'\s'))],
              decoration: InputDecoration(labelText: l10n.emailLabel, errorText: _error, errorMaxLines: 3),
              validator: (v) {
                final value = v?.trim() ?? '';
                if (value.isEmpty) return l10n.emailRequired;
                if (!_emailPattern.hasMatch(value)) return l10n.emailInvalid;
                return null;
              },
              onFieldSubmitted: (_) => _send(),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: _busy ? null : () => Navigator.of(context).pop(false), child: Text(l10n.cancel)),
        TextButton(
          key: const Key('forgot.send'),
          onPressed: _busy ? null : _send,
          child: Text(_busy ? l10n.forgotPasswordSending : l10n.forgotPasswordSend),
        ),
      ],
    );
  }
}
