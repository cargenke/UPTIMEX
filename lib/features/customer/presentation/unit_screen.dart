import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:uptimex/core/theme/app_tokens.dart';
import 'package:uptimex/core/theme/theme_extensions.dart';
import 'package:uptimex/core/utils/formatters.dart';
import 'package:uptimex/core/utils/insets.dart';
import 'package:uptimex/core/widgets/error_view.dart';
import 'package:uptimex/core/widgets/section_card.dart';
import 'package:uptimex/core/widgets/skeleton.dart';
import 'package:uptimex/features/customer/application/customer_providers.dart';
import 'package:uptimex/features/customer/domain/customer_models.dart';
import 'package:uptimex/features/customer/presentation/customer_widgets.dart';
import 'package:uptimex/features/customer/presentation/equipment_screen.dart';
import 'package:uptimex/l10n/app_localizations.dart';
import 'package:uptimex/router.dart';

IconData _typeIcon(String key) => switch (key) {
  'service' => LucideIcons.calendarCheck,
  'repair' => LucideIcons.wrench,
  'breakdown' => LucideIcons.siren,
  'spare_parts' => LucideIcons.package,
  'units' => LucideIcons.truck,
  'amc' => LucideIcons.shieldCheck,
  _ => LucideIcons.messageSquarePlus,
};

/// One unit (GET /equipment/{id}): facts, AMC cover, what can be raised for it,
/// and its past requests.
class UnitScreen extends ConsumerWidget {
  const UnitScreen({required this.unitId, super.key});

  final String unitId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final async = ref.watch(unitProvider(unitId));
    final d = async.value;
    return Scaffold(
      appBar: AppBar(title: Text(d?.unit.name ?? l10n.navEquipment)),
      body: RefreshIndicator(
        onRefresh: () => ref.read(unitProvider(unitId).notifier).refresh(),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(AppSpacing.lg).withSafeBottom(context),
          children: [
            const CustomerOfflineBanner(),
            if (d != null)
              ..._content(context, l10n, d)
            else if (async.error case final e?)
              ErrorView(error: e, onRetry: () => ref.invalidate(unitProvider(unitId)))
            else
              const SkeletonJobCard(tall: true),
          ],
        ),
      ),
    );
  }

  List<Widget> _content(BuildContext context, AppLocalizations l10n, EquipmentDetail d) {
    const gap = SizedBox(height: AppSpacing.lg);
    final u = d.unit;
    final theme = Theme.of(context);
    final muted = context.brandColors.mutedText;
    return [
      SectionCard(
        title: u.name,
        icon: LucideIcons.cog,
        trailing: u.onAmc ? AmcChip(unit: u) : null,
        children: [
          InfoRow(label: l10n.fieldProductLine, value: u.line),
          InfoRow(label: l10n.fieldManufacturer, value: u.manufacturer),
          InfoRow(label: l10n.fieldModel, value: u.model),
          InfoRow(label: l10n.fieldSerial, value: u.serialNumber),
          InfoRow(label: l10n.fieldSite, value: u.site),
          InfoRow(label: l10n.fieldInstalled, value: u.installedOn),
          InfoRow(
            key: const Key('unit.maintenance'),
            label: l10n.unitMaintenance,
            value: switch ((u.onAmc, u.amcUntil)) {
              (false, _) => l10n.unitNoAmc,
              (true, final until?) => l10n.unitUnderAmcUntil(u.amcLabel ?? l10n.amcCovered, AppFormat.shortDate(until)),
              (true, null) => l10n.unitUnderAmc(u.amcLabel ?? l10n.amcCovered),
            },
          ),
        ],
      ),
      if (d.requestTypes.isNotEmpty) ...[
        gap,
        Text(l10n.unitRequestsTitle, style: theme.textTheme.titleMedium),
        const SizedBox(height: AppSpacing.sm),
        for (final t in d.requestTypes)
          Card(
            key: Key('unit.request.${t.key}'),
            child: ListTile(
              minTileHeight: AppSizes.minTap,
              leading: Icon(_typeIcon(t.key)),
              title: Text(t.label),
              subtitle: switch ((t.key, u.amcUntil)) {
                // Already covered: the AMC card is about renewing or upgrading.
                ('amc', final until?) when u.onAmc => Text(l10n.unitAmcRenewHint(AppFormat.shortDate(until))),
                _ => (t.hint ?? '').isEmpty ? null : Text(t.hint!),
              },
              trailing: const Icon(LucideIcons.chevronRight, size: 20),
              onTap: () => context.push(switch (t) {
                RequestTypeCard(opensAmcPackages: true) || RequestTypeCard(key: 'amc') => AppRoutes.customerAmc(u.id),
                RequestTypeCard(searchesUnits: true) ||
                RequestTypeCard(key: 'units') => AppRoutes.customerUnitsOn(u.id),
                _ => AppRoutes.customerRaise(u.id, t.key),
              }),
            ),
          ),
      ],
      gap,
      Text(l10n.unitHistoryTitle, style: theme.textTheme.titleMedium),
      const SizedBox(height: AppSpacing.sm),
      if (d.history.isEmpty)
        Text(l10n.unitHistoryEmpty, style: theme.textTheme.bodyMedium?.copyWith(color: muted))
      else
        for (final r in d.history)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: RequestTile(request: r, onTap: () => context.push(AppRoutes.customerRequest(r.id))),
          ),
    ];
  }
}
