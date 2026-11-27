import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:uptimex/core/theme/app_tokens.dart';
import 'package:uptimex/core/theme/theme_extensions.dart';
import 'package:uptimex/core/widgets/empty_state.dart';
import 'package:uptimex/core/widgets/error_view.dart';
import 'package:uptimex/core/widgets/section_card.dart';
import 'package:uptimex/core/widgets/skeleton.dart';
import 'package:uptimex/core/widgets/status_banner.dart';
import 'package:uptimex/features/auth/application/auth_controller.dart';
import 'package:uptimex/features/customer/application/customer_providers.dart';
import 'package:uptimex/features/customer/domain/customer_models.dart';
import 'package:uptimex/features/customer/presentation/customer_widgets.dart';
import 'package:uptimex/features/customer/presentation/raise_request_screen.dart';
import 'package:uptimex/l10n/app_localizations.dart';
import 'package:uptimex/router.dart';

/// Customer Home (GET /overview): counts, quick links, the service to rate, open
/// requests and the fleet by product line.
class CustomerHomeScreen extends ConsumerWidget {
  const CustomerHomeScreen({super.key});

  Future<void> _refresh(WidgetRef ref) => Future.wait([
    ref.read(overviewProvider.notifier).refresh(),
    ref.read(customerMeProvider.notifier).refresh(),
  ]);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final auth = ref.watch(authControllerProvider);
    final account = auth is CustomerSignedIn ? auth.account : null;
    final me = ref.watch(customerMeProvider).value;
    final overview = ref.watch(overviewProvider);
    final name = account?.name ?? '';

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(name.isEmpty ? l10n.homeHelloNoName : l10n.homeHello(name)),
            if (account?.company case final c?) Text(c, style: theme.textTheme.bodySmall),
          ],
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () => _refresh(ref),
        child: ListView(
          key: const Key('customer.home'),
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            const CustomerOfflineBanner(),
            ...switch (overview) {
              AsyncValue(value: final o?) => _content(context, ref, l10n, o, me),
              AsyncValue(error: final e?) => [ErrorView(error: e, onRetry: () => unawaited(_refresh(ref)))],
              _ => const [SkeletonJobCard(tall: true), SizedBox(height: AppSpacing.md), SkeletonJobCard()],
            },
          ],
        ),
      ),
    );
  }

  List<Widget> _content(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
    CustomerOverview o,
    CustomerMe? me,
  ) {
    const gap = SizedBox(height: AppSpacing.lg);
    final muted = context.brandColors.mutedText;
    final theme = Theme.of(context);
    final feedback = o.feedbackDue;
    return [
      // The web portal's "Request help": the main thing customers come for.
      FilledButton.icon(
        key: const Key('home.requestHelp'),
        style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(AppSizes.primaryButtonHeight)),
        onPressed: () => openRequestHelp(context, ref),
        icon: const Icon(LucideIcons.lifeBuoy, size: 20),
        label: Text(l10n.requestHelp),
      ),
      gap,
      _Counts(overview: o),
      if (me?.canOrderParts ?? false) ...[
        gap,
        FilledButton.tonalIcon(
          key: const Key('home.orderParts'),
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(AppSizes.minTap)),
          onPressed: () => context.push(AppRoutes.customerOrderParts),
          icon: const Icon(LucideIcons.package, size: 20),
          label: Text(
            me!.quickLinks.where((q) => q.type == 'spare_parts').firstOrNull?.label ?? l10n.navOrderParts,
          ),
        ),
      ],
      if (me?.quickLinks.where((q) => q.type == 'units').firstOrNull case final units?) ...[
        const SizedBox(height: AppSpacing.sm),
        OutlinedButton.icon(
          key: const Key('home.orderUnits'),
          style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(AppSizes.minTap)),
          onPressed: () => context.push(AppRoutes.customerOrderUnits),
          icon: const Icon(LucideIcons.truck, size: 20),
          label: Text(units.label),
        ),
      ],
      if (feedback != null) ...[
        gap,
        StatusBanner(
          key: const Key('home.feedbackDue'),
          tone: BannerTone.info,
          icon: LucideIcons.star,
          title: l10n.homeFeedbackTitle,
          detail: [feedback.type, feedback.number, feedback.unit].whereType<String>().join(' · '),
          onTap: () => context.push(AppRoutes.customerRequest(feedback.requestId)),
        ),
      ],
      gap,
      Row(
        children: [
          Expanded(child: Text(l10n.homeOpenRequests, style: theme.textTheme.titleMedium)),
          TextButton(onPressed: () => context.go(AppRoutes.customerRequests), child: Text(l10n.homeSeeAll)),
        ],
      ),
      if (o.recent.isEmpty)
        Text(l10n.homeNoOpenRequests, style: theme.textTheme.bodyMedium?.copyWith(color: muted))
      else
        for (final r in o.recent)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: RequestTile(request: r, onTap: () => context.push(AppRoutes.customerRequest(r.id))),
          ),
      if (o.fleet.isNotEmpty) ...[
        gap,
        SectionCard(
          title: l10n.homeFleetTitle,
          icon: LucideIcons.cog,
          children: [
            for (final f in o.fleet)
              ListTile(
                key: Key('fleet.${f.key}'),
                contentPadding: EdgeInsets.zero,
                minTileHeight: AppSizes.minTap,
                minVerticalPadding: AppSpacing.sm,
                leading: FleetPicture(row: f),
                title: Text(f.name),
                subtitle: Text(
                  [l10n.fleetUnits(f.count), f.hint].whereType<String>().where((s) => s.isNotEmpty).join(' · '),
                ),
                trailing: const Icon(LucideIcons.chevronRight, size: 20),
                onTap: () => context.go(AppRoutes.customerEquipmentOnLine(f.key)),
              ),
          ],
        ),
      ] else if (o.units == 0 && !(me?.partsByProductLine ?? false)) ...[
        gap,
        EmptyState(icon: LucideIcons.cog, title: l10n.equipmentNone),
      ],
    ];
  }
}

class _Counts extends StatelessWidget {
  const _Counts({required this.overview});

  final CustomerOverview overview;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final open = AppRoutes.customerRequestsShowing(closed: false);
    // Each tile opens its list, as on the web portal; breakdowns turn red when any are open.
    final tiles = [
      (l10n.homeUnits, overview.units, LucideIcons.cog, AppRoutes.customerEquipment, false),
      (l10n.homeOpenRequests, overview.openRequests, LucideIcons.messagesSquare, open, false),
      (l10n.homeOpenBreakdowns, overview.openBreakdowns, LucideIcons.siren, open, overview.openBreakdowns > 0),
      (
        l10n.homeCompleted90,
        overview.completed90Days,
        LucideIcons.circleCheck,
        AppRoutes.customerRequestsShowing(closed: true),
        false,
      ),
    ];
    final alert = theme.colorScheme.error;
    // Tile height follows the text size (a fixed aspect ratio overflowed on small
    // phones and with large text).
    final scale = MediaQuery.textScalerOf(context);
    return GridView(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: AppSpacing.sm,
        crossAxisSpacing: AppSpacing.sm,
        mainAxisExtent: AppSpacing.md * 2 + scale.scale(30) + scale.scale(18) + 4,
      ),
      children: [
        for (final (label, value, icon, route, urgent) in tiles)
          Card(
            key: Key('home.count.$label'),
            shape: urgent
                ? RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.card),
                    side: BorderSide(color: alert),
                  )
                : null,
            child: InkWell(
              borderRadius: BorderRadius.circular(AppRadius.card),
              onTap: () => context.go(route),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: MergeSemantics(
                  child: Semantics(
                    button: true,
                    child: Row(
                      children: [
                        Icon(icon, size: 20, color: urgent ? alert : context.brandColors.mutedText),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                '$value',
                                style: theme.textTheme.titleLarge?.copyWith(color: urgent ? alert : null),
                              ),
                              Text(label, style: theme.textTheme.bodySmall, overflow: TextOverflow.ellipsis),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
