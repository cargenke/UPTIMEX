import 'package:flutter/material.dart';
import 'package:uptimex/core/theme/app_tokens.dart';
import 'package:uptimex/core/theme/theme_extensions.dart';

/// In-app status banner: an icon, a short bold line and one line of detail,
/// on a tinted background. It never relies on colour alone, so the icon and
/// title are required. It sits in the layout and pushes content down; it never
/// overlays the primary action.
class StatusBanner extends StatelessWidget {
  const StatusBanner({
    required this.tone,
    required this.icon,
    required this.title,
    this.detail,
    this.actionLabel,
    this.onAction,
    this.onTap,
    this.footer,
    super.key,
  });

  final BannerTone tone;
  final IconData icon;
  final String title;
  final String? detail;
  final String? actionLabel;
  final VoidCallback? onAction;
  final VoidCallback? onTap;

  /// Extra controls under the text (e.g. the conflict banner's two choices).
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final colors = context.statusColors.forBanner(tone);
    final theme = Theme.of(context);
    final onTint = theme.colorScheme.onSurface;

    return Semantics(
      container: true,
      liveRegion: true,
      label: [title, detail].whereType<String>().join('. '),
      excludeSemantics: onAction == null && footer == null,
      child: Material(
        color: colors.container,
        borderRadius: BorderRadius.circular(AppRadius.card),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.card),
          child: Container(
            constraints: const BoxConstraints(minHeight: AppSizes.minTap),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.md,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.card),
              border: Border.all(
                color: colors.foreground.withValues(alpha: 0.35),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, size: 20, color: colors.foreground),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: onTint,
                        ),
                      ),
                      if (detail != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          detail!,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: onTint,
                          ),
                        ),
                      ],
                      if (footer != null) ...[
                        const SizedBox(height: AppSpacing.sm),
                        footer!,
                      ],
                    ],
                  ),
                ),
                if (actionLabel != null && onAction != null) ...[
                  const SizedBox(width: AppSpacing.sm),
                  TextButton(
                    onPressed: onAction,
                    style: TextButton.styleFrom(
                      foregroundColor: colors.foreground,
                    ),
                    child: Text(actionLabel!),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
