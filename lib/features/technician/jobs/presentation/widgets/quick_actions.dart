import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:uptimex/core/utils/launchers.dart';
import 'package:uptimex/l10n/app_localizations.dart';

Future<void> _open(BuildContext context, Uri uri, String failureText) async {
  final ok = await openExternal(uri);
  if (!ok && context.mounted) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(failureText)));
  }
}

/// "Navigate" opens Google Maps (or the default maps app). Hidden when there is
/// no location to go on.
class NavigateButton extends StatelessWidget {
  const NavigateButton({required this.uri, this.expanded = false, super.key});

  final Uri? uri;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final target = uri;
    if (target == null) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final button = OutlinedButton.icon(
      onPressed: () => _open(context, target, l10n.couldNotOpenMaps),
      icon: const Icon(LucideIcons.navigation, size: 18),
      label: Text(l10n.navigate),
    );
    return expanded ? SizedBox(width: double.infinity, child: button) : button;
  }
}

/// "Call customer" opens the dialler. Hidden without a valid phone number.
class CallButton extends StatelessWidget {
  const CallButton({required this.phone, this.expanded = false, super.key});

  final String? phone;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final uri = buildTelUri(phone);
    if (uri == null) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final button = OutlinedButton.icon(
      onPressed: () => _open(context, uri, l10n.couldNotStartCall),
      icon: const Icon(LucideIcons.phone, size: 18),
      label: Text(l10n.callCustomer),
    );
    return expanded ? SizedBox(width: double.infinity, child: button) : button;
  }
}
