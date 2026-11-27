import 'dart:async';

import 'package:flutter/material.dart';
import 'package:uptimex/l10n/app_localizations.dart';

/// Asks "Discard your changes?" before back (gesture, button, sheet barrier) throws
/// away what was typed. [isDirty] is checked when back is pressed, so text fields
/// don't need to rebuild the screen. Programmatic `Navigator.pop` (after a successful
/// send) is not affected.
class UnsavedChangesGuard extends StatelessWidget {
  const UnsavedChangesGuard({required this.isDirty, required this.child, super.key});

  final bool Function() isDirty;
  final Widget child;

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    onPopInvokedWithResult: (didPop, _) {
      if (didPop) return;
      unawaited(_maybeLeave(context));
    },
    child: child,
  );

  Future<void> _maybeLeave(BuildContext context) async {
    final navigator = Navigator.of(context);
    if (!isDirty() || await confirmDiscardChanges(context)) navigator.pop();
  }
}

Future<bool> confirmDiscardChanges(BuildContext context) async {
  final l10n = AppLocalizations.of(context);
  final ok = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      title: Text(l10n.discardChangesTitle),
      content: Text(l10n.discardChangesBody),
      actions: [
        TextButton(onPressed: () => Navigator.of(c).pop(false), child: Text(l10n.keepEditing)),
        TextButton(
          key: const Key('discardChanges.confirm'),
          style: TextButton.styleFrom(foregroundColor: Theme.of(c).colorScheme.error),
          onPressed: () => Navigator.of(c).pop(true),
          child: Text(l10n.discardAction),
        ),
      ],
    ),
  );
  return ok ?? false;
}
