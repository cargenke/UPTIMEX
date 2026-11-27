import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:uptimex/core/theme/app_tokens.dart';
import 'package:uptimex/core/theme/theme_extensions.dart';
import 'package:uptimex/core/utils/formatters.dart';
import 'package:uptimex/core/widgets/empty_state.dart';
import 'package:uptimex/core/widgets/error_view.dart';
import 'package:uptimex/core/widgets/skeleton.dart';
import 'package:uptimex/features/customer/application/customer_providers.dart';
import 'package:uptimex/features/customer/domain/customer_models.dart';
import 'package:uptimex/features/customer/presentation/customer_widgets.dart';
import 'package:uptimex/features/customer/presentation/order_parts_screen.dart';
import 'package:uptimex/l10n/app_localizations.dart';
import 'package:uptimex/router.dart';

/// The second tab: Equipment, or Order parts for a customer with no equipment.
class EquipmentTab extends ConsumerWidget {
  const EquipmentTab({this.initialLine, super.key});

  final String? initialLine;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final partsOnly = ref.watch(customerMeProvider).value?.partsByProductLine ?? false;
    return partsOnly
        ? const OrderPartsScreen(asTab: true)
        : EquipmentScreen(key: ValueKey(initialLine), initialLine: initialLine);
  }
}

/// "AMC until 11 Nov 2027" (or "On AMC" with no end date).
class AmcChip extends StatelessWidget {
  const AmcChip({required this.unit, super.key});

  final EquipmentUnit unit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.statusColors.info;
    final until = unit.amcUntil;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
      decoration: BoxDecoration(color: t.container, borderRadius: BorderRadius.circular(AppRadius.chip)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(LucideIcons.shieldCheck, size: 14, color: t.foreground),
          const SizedBox(width: AppSpacing.xs),
          Text(
            until == null ? l10n.amcCovered : l10n.amcUntil(AppFormat.shortDate(until)),
            style: Theme.of(context).textTheme.labelMedium?.copyWith(color: t.foreground),
          ),
        ],
      ),
    );
  }
}

class EquipmentScreen extends ConsumerStatefulWidget {
  const EquipmentScreen({this.initialLine, super.key});

  final String? initialLine;

  @override
  ConsumerState<EquipmentScreen> createState() => _EquipmentScreenState();
}

class _EquipmentScreenState extends ConsumerState<EquipmentScreen> {
  final _search = TextEditingController();
  Timer? _debounce;
  late var _filter = EquipmentFilter(line: widget.initialLine);

  /// The fleet from the unfiltered list, so the line chips stay while filtering.
  List<FleetRow> _fleet = const [];

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  void _onSearch(String q) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      if (mounted) setState(() => _filter = EquipmentFilter(line: _filter.line, query: q.trim()));
    });
  }

  bool _onScroll(ScrollNotification n) {
    if (n.metrics.extentAfter < 400) unawaited(ref.read(equipmentListProvider(_filter).notifier).loadMore());
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final list = ref.watch(equipmentListProvider(_filter));
    if (list.value?.extra case final List<FleetRow> f when f.isNotEmpty) _fleet = f;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.navEquipment)),
      body: NotificationListener<ScrollNotification>(
        onNotification: _onScroll,
        child: RefreshIndicator(
          onRefresh: () => ref.read(equipmentListProvider(_filter).notifier).refresh(),
          child: ListView(
            key: const Key('customer.equipment'),
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              const CustomerOfflineBanner(),
              TextField(
                key: const Key('equipment.search'),
                controller: _search,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: l10n.equipmentSearchHint,
                  prefixIcon: const Icon(LucideIcons.search, size: 20),
                ),
                onChanged: _onSearch,
              ),
              if (_fleet.length > 1) ...[
                const SizedBox(height: AppSpacing.md),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final (key, label) in [
                        (null, l10n.equipmentAllLines),
                        for (final f in _fleet) (f.key, f.name),
                      ])
                        Padding(
                          padding: const EdgeInsets.only(right: AppSpacing.sm),
                          child: ChoiceChip(
                            key: Key('equipment.line.${key ?? 'all'}'),
                            label: Text(label),
                            selected: _filter.line == key,
                            onSelected: (_) =>
                                setState(() => _filter = EquipmentFilter(line: key, query: _filter.query)),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.md),
              ...switch (list) {
                AsyncValue(value: final p?) when p.items.isEmpty => [
                  EmptyState(
                    icon: LucideIcons.cog,
                    title: _filter.isPlain ? l10n.equipmentNone : l10n.equipmentEmpty,
                    detail: _filter.isPlain ? null : l10n.equipmentEmptyDetail,
                  ),
                ],
                AsyncValue(value: final p?) => [
                  for (final u in p.items) UnitTile(unit: u),
                  if (p.loadingMore)
                    const Padding(
                      padding: EdgeInsets.all(AppSpacing.lg),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                ],
                AsyncValue(error: final e?) => [
                  ErrorView(error: e, onRetry: () => ref.invalidate(equipmentListProvider(_filter))),
                ],
                _ => const [SkeletonJobCard(), SizedBox(height: AppSpacing.md), SkeletonJobCard()],
              },
            ],
          ),
        ),
      ),
    );
  }
}

/// A unit row: name, line · model · serial, site, AMC and open requests. Opens the
/// unit page, or calls [onTap] (the unit picker).
class UnitTile extends StatelessWidget {
  const UnitTile({required this.unit, this.onTap, super.key});

  final EquipmentUnit unit;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final muted = context.brandColors.mutedText;
    final u = unit;
    return Card(
      key: Key('unit.${u.id}'),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.card),
        onTap: onTap ?? () => context.push(AppRoutes.customerUnit(u.id)),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(u.name, style: theme.textTheme.titleSmall),
              Text(
                [u.line, u.model, u.serialNumber].whereType<String>().where((s) => s.isNotEmpty).join(' · '),
                style: theme.textTheme.bodyMedium?.copyWith(color: muted),
              ),
              if (u.site case final s?) Text(s, style: theme.textTheme.bodySmall?.copyWith(color: muted)),
              if (u.onAmc || u.openRequests > 0) ...[
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.xs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (u.onAmc) AmcChip(unit: u),
                    if (u.openRequests > 0)
                      ToneChip(tone: RequestTone.active, label: l10n.unitOpenRequests(u.openRequests)),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
