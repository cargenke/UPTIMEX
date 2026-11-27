import 'package:flutter/material.dart';
import 'package:uptimex/core/theme/app_tokens.dart';

/// Full-width, solid red primary action. Disabled with a spinner while [busy],
/// which prevents double submission.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    required this.label,
    required this.onPressed,
    this.busy = false,
    this.busyLabel,
    this.icon,
    super.key,
  });

  final String label;
  final String? busyLabel;
  final VoidCallback? onPressed;
  final bool busy;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final onPrimary = Theme.of(context).colorScheme.onPrimary;
    final child = busy
        ? Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox.square(
                dimension: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2.4,
                  color: onPrimary,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Flexible(child: Text(busyLabel ?? label, overflow: TextOverflow.ellipsis)),
            ],
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 20),
                const SizedBox(width: AppSpacing.sm),
              ],
              Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
            ],
          );

    return Semantics(
      button: true,
      enabled: !busy && onPressed != null,
      label: busy ? (busyLabel ?? label) : label,
      excludeSemantics: true,
      child: SizedBox(
        width: double.infinity,
        child: FilledButton(
          onPressed: busy ? null : onPressed,
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(AppSizes.primaryButtonHeight),
            // Keep red while busy so the button doesn't seem to vanish.
            disabledBackgroundColor: busy ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.75) : null,
            disabledForegroundColor: busy ? onPrimary : null,
          ),
          child: child,
        ),
      ),
    );
  }
}
