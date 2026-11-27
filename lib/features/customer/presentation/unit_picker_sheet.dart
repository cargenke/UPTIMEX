import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:uptimex/core/theme/app_tokens.dart';
import 'package:uptimex/core/widgets/empty_state.dart';
import 'package:uptimex/core/widgets/error_view.dart';
import 'package:uptimex/core/widgets/skeleton.dart';
import 'package:uptimex/features/customer/application/customer_providers.dart';
import 'package:uptimex/features/customer/domain/customer_models.dart';
import 'package:uptimex/features/customer/presentation/equipment_screen.dart';
import 'package:uptimex/l10n/app_localizations.dart';

/// "Which unit?": the customer's units with search (GET /equipment?q=). Returns the
/// chosen unit, or null if the sheet was closed.
Future<EquipmentUnit?> showUnitPicker(BuildContext context) => showModalBottomSheet<EquipmentUnit>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  showDragHandle: true,
  builder: (_) => const FractionallySizedBox(heightFactor: 0.9, child: UnitPicker()),
);

class UnitPicker extends ConsumerStatefulWidget {
  const UnitPicker({super.key});

  @override
  ConsumerState<UnitPicker> createState() => _UnitPickerState();
}

class _UnitPickerState extends ConsumerState<UnitPicker> {
  final _search = TextEditingController();
  Timer? _debounce;
  var _filter = const EquipmentFilter();

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  void _onSearch(String q) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      if (mounted) setState(() => _filter = EquipmentFilter(query: q.trim()));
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
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l10n.unitPickerTitle, style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: AppSpacing.md),
                TextField(
                  key: const Key('unitPicker.search'),
                  controller: _search,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: l10n.equipmentSearchHint,
                    prefixIcon: const Icon(LucideIcons.search, size: 20),
                  ),
                  onChanged: _onSearch,
                ),
              ],
            ),
          ),
          Expanded(
            child: NotificationListener<ScrollNotification>(
              onNotification: _onScroll,
              child: ListView(
                key: const Key('unitPicker.list'),
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  0,
                  AppSpacing.lg,
                  AppSpacing.lg + MediaQuery.paddingOf(context).bottom,
                ),
                children: switch (list) {
                  AsyncValue(value: final p?) when p.items.isEmpty => [
                    EmptyState(
                      icon: LucideIcons.cog,
                      title: _filter.isPlain ? l10n.equipmentNone : l10n.equipmentEmpty,
                    ),
                  ],
                  AsyncValue(value: final p?) => [
                    for (final u in p.items)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                        child: UnitTile(
                          key: Key('unitPicker.unit.${u.id}'),
                          unit: u,
                          onTap: () => Navigator.of(context).pop(u),
                        ),
                      ),
                    if (p.loadingMore) const Center(child: CircularProgressIndicator()),
                  ],
                  AsyncValue(error: final e?) => [
                    ErrorView(error: e, onRetry: () => ref.invalidate(equipmentListProvider(_filter))),
                  ],
                  _ => const [SkeletonJobCard(), SizedBox(height: AppSpacing.sm), SkeletonJobCard()],
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
