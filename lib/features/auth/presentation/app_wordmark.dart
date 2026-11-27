import 'package:flutter/material.dart';
import 'package:uptimex/core/theme/app_tokens.dart';
import 'package:uptimex/core/widgets/brand_logo.dart';
import 'package:uptimex/l10n/app_localizations.dart';

/// C&G logo with "UptimeX" set in Inter beneath it (splash and login). This is
/// not an invented logo: the name is plain text.
class AppWordmark extends StatelessWidget {
  const AppWordmark({this.showTagline = true, super.key});

  final bool showTagline;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const BrandLogo(height: 64),
        const SizedBox(height: AppSpacing.lg),
        Text(
          l10n.appName,
          style: theme.textTheme.headlineMedium?.copyWith(letterSpacing: -0.5),
          textAlign: TextAlign.center,
        ),
        if (showTagline) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.tagline,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ],
    );
  }
}
