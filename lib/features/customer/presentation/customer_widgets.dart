import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:uptimex/core/config/app_config.dart';
import 'package:uptimex/core/theme/app_tokens.dart';
import 'package:uptimex/core/theme/theme_extensions.dart';
import 'package:uptimex/core/widgets/status_banner.dart';
import 'package:uptimex/features/customer/application/customer_providers.dart';
import 'package:uptimex/features/customer/domain/customer_models.dart';
import 'package:uptimex/l10n/app_localizations.dart';

/// Whether [url] is on the customer API's own host (https or the API's scheme).
/// Pictures from anywhere else aren't loaded.
bool isPortalImage(String? url, String apiBase) {
  if (url == null || url.isEmpty) return false;
  final u = Uri.tryParse(url);
  final api = Uri.tryParse(apiBase);
  return u != null && api != null && u.hasScheme && u.scheme == api.scheme && u.host == api.host;
}

/// A product line's picture, as on the portal's overview. Shows the two-letter
/// badge while it loads, if it fails (offline, say), or if the line has none.
class FleetPicture extends ConsumerWidget {
  const FleetPicture({required this.row, this.size = 56, super.key});

  final FleetRow row;
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final badge = Center(
      child: Text(
        row.badge ?? row.name.characters.take(2).toString().toUpperCase(),
        style: theme.textTheme.titleSmall?.copyWith(color: theme.colorScheme.onSecondaryContainer),
      ),
    );
    final url = row.image;
    final show = isPortalImage(url, ref.watch(appConfigProvider).customerBaseUrl);
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.chip),
      child: ColoredBox(
        color: theme.colorScheme.secondaryContainer,
        child: SizedBox.square(
          dimension: size,
          child: !show
              ? badge
              : Image.network(
                  url!,
                  key: Key('fleet.${row.key}.image'),
                  fit: BoxFit.cover,
                  // Decoded at the size drawn, not the full photo.
                  cacheWidth: (size * MediaQuery.devicePixelRatioOf(context)).round(),
                  semanticLabel: row.name,
                  frameBuilder: (context, child, frame, sync) => frame == null && !sync ? badge : child,
                  errorBuilder: (context, error, stack) => badge,
                ),
        ),
      ),
    );
  }
}

/// Request tones use the same status colours as technician jobs:
/// booked = dispatched blue, active = in-progress teal, held = paused amber,
/// done = completed green, stopped / waiting = neutral grey.
Tone toneColors(BuildContext context, RequestTone t) {
  final c = context.statusColors;
  return switch (t) {
    RequestTone.booked => c.dispatched,
    RequestTone.active => c.inProgress,
    RequestTone.held => c.paused,
    RequestTone.done => c.completed,
    RequestTone.stopped => c.cancelled,
    RequestTone.waiting || RequestTone.unknown => c.unknown,
  };
}

IconData toneIcon(RequestTone t) => switch (t) {
  RequestTone.booked => LucideIcons.calendarClock,
  RequestTone.active => LucideIcons.play,
  RequestTone.held => LucideIcons.pause,
  RequestTone.done => LucideIcons.circleCheck,
  RequestTone.stopped => LucideIcons.circleX,
  RequestTone.waiting || RequestTone.unknown => LucideIcons.hourglass,
};

/// The request's status in the customer's words, coloured by tone, always with an icon.
class ToneChip extends StatelessWidget {
  const ToneChip({required this.tone, required this.label, super.key});

  final RequestTone tone;
  final String label;

  @override
  Widget build(BuildContext context) {
    final t = toneColors(context, tone);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
      decoration: BoxDecoration(color: t.container, borderRadius: BorderRadius.circular(AppRadius.chip)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(toneIcon(tone), size: 14, color: t.foreground),
          const SizedBox(width: AppSpacing.xs),
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(color: t.foreground),
            ),
          ),
        ],
      ),
    );
  }
}

/// "You're offline" for customer screens: what's shown is the last loaded copy,
/// and sending is off until the signal returns.
class CustomerOfflineBanner extends ConsumerWidget {
  const CustomerOfflineBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(customerOnlineProvider)) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: StatusBanner(
        key: const Key('customer.offline'),
        tone: BannerTone.neutral,
        icon: LucideIcons.wifiOff,
        title: l10n.customerOfflineTitle,
        detail: l10n.customerOfflineDetail,
      ),
    );
  }
}

/// A request in a list: number and type, unit, status chip and dates.
class RequestTile extends StatelessWidget {
  const RequestTile({required this.request, required this.onTap, super.key});

  final RequestSummary request;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final muted = context.brandColors.mutedText;
    final r = request;
    final when = [
      if (r.visit case final v?) l10n.requestVisitOn(v) else if (r.raisedOn case final d?) l10n.requestRaisedOn(d),
    ];
    return Card(
      key: Key('request.${r.id}'),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.card),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      [r.type, r.number].whereType<String>().join(' · '),
                      style: theme.textTheme.titleSmall,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (r.isBreakdown) ...[
                    const SizedBox(width: AppSpacing.sm),
                    Icon(LucideIcons.siren, size: 16, color: context.statusColors.danger.foreground),
                    const SizedBox(width: AppSpacing.xs),
                    Text(
                      l10n.requestUrgent,
                      style: theme.textTheme.labelMedium?.copyWith(color: context.statusColors.danger.foreground),
                    ),
                  ],
                ],
              ),
              if (r.unit case final u?) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(u, style: theme.textTheme.bodyMedium?.copyWith(color: muted)),
              ],
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.xs,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (r.status case final s?) ToneChip(tone: r.tone, label: s),
                  for (final w in when) Text(w, style: theme.textTheme.bodySmall?.copyWith(color: muted)),
                  if (r.billing == 'amc')
                    Text(
                      l10n.billingAmcTitle,
                      key: Key('request.${r.id}.amc'),
                      style: theme.textTheme.labelMedium?.copyWith(color: context.statusColors.info.foreground),
                    )
                  else if (r.billing == 'paid')
                    Text(l10n.raiseBillingPaid, style: theme.textTheme.bodySmall?.copyWith(color: muted)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Request progress: done steps ticked, skipped ones marked "Not needed".
class StepList extends StatelessWidget {
  const StepList({required this.steps, super.key});

  final List<ProgressStep> steps;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.statusColors;
    final muted = context.brandColors.mutedText;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final s in steps)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: MergeSemantics(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    s.skipped ? LucideIcons.circleMinus : (s.done ? LucideIcons.circleCheck : LucideIcons.circle),
                    size: 20,
                    color: s.done && !s.skipped ? colors.completed.foreground : muted,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.label,
                          style: theme.textTheme.bodyMedium?.copyWith(color: s.done ? null : muted),
                        ),
                        if (s.skipped)
                          Text(l10n.requestStepSkipped, style: theme.textTheme.bodySmall?.copyWith(color: muted))
                        else if (s.at case final at?)
                          Text(at, style: theme.textTheme.bodySmall?.copyWith(color: muted)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
