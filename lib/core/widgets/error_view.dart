import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:uptimex/core/errors/failure.dart';
import 'package:uptimex/core/errors/failure_messages.dart';
import 'package:uptimex/core/theme/theme_extensions.dart';
import 'package:uptimex/core/widgets/status_banner.dart';
import 'package:uptimex/l10n/app_localizations.dart';

/// Load error as a crimson banner with an icon, a title, friendly detail and Retry.
class ErrorView extends StatelessWidget {
  const ErrorView({
    required this.error,
    required this.onRetry,
    this.title,
    super.key,
  });

  final Object error;
  final VoidCallback onRetry;
  final String? title;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final failure = error is Failure ? error as Failure : UnknownFailure(debugMessage: '$error');
    final offline = failure is NetworkFailure;
    return StatusBanner(
      tone: offline ? BannerTone.neutral : BannerTone.danger,
      icon: offline ? LucideIcons.wifiOff : LucideIcons.circleAlert,
      title: title ?? l10n.loadFailedTitle,
      detail: failure.message(l10n),
      actionLabel: l10n.retry,
      onAction: onRetry,
    );
  }
}
