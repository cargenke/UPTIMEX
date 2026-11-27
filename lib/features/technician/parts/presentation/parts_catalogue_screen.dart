import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:uptimex/core/errors/failure.dart';
import 'package:uptimex/core/errors/failure_messages.dart';
import 'package:uptimex/core/theme/app_tokens.dart';
import 'package:uptimex/core/theme/theme_extensions.dart';
import 'package:uptimex/core/utils/insets.dart';
import 'package:uptimex/core/widgets/empty_state.dart';
import 'package:uptimex/core/widgets/error_view.dart';
import 'package:uptimex/core/widgets/primary_button.dart';
import 'package:uptimex/data/sync/sync_engine.dart';
import 'package:uptimex/domain/entities/job_media.dart';
import 'package:uptimex/features/technician/jobs/presentation/job_format.dart';
import 'package:uptimex/features/technician/parts/application/parts_providers.dart';
import 'package:uptimex/features/technician/parts/presentation/parts_section.dart';
import 'package:uptimex/l10n/app_localizations.dart';

/// Searchable parts catalogue for one job. Typing is debounced; tapping a
/// result asks for the quantity and adds it to the job.
class PartsCatalogueScreen extends ConsumerStatefulWidget {
  const PartsCatalogueScreen({required this.jobId, this.jobNumber, super.key});

  final String jobId;

  /// For the Sync screen's labels if the part is queued.
  final String? jobNumber;

  static const debounce = Duration(milliseconds: 400);

  @override
  ConsumerState<PartsCatalogueScreen> createState() => _PartsCatalogueScreenState();
}

class _PartsCatalogueScreenState extends ConsumerState<PartsCatalogueScreen> {
  final _search = TextEditingController();
  Timer? _debounce;
  String _query = '';

  /// The last results, shown while the next search loads.
  PartsCatalogue? _last;

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  void _onChanged(String text) {
    _debounce?.cancel();
    _debounce = Timer(PartsCatalogueScreen.debounce, () {
      if (mounted) setState(() => _query = text.trim());
    });
  }

  Future<void> _pick(CatalogueItem item) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final added = await showModalBottomSheet<WriteOutcome>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => _QuantitySheet(jobId: widget.jobId, jobNumber: widget.jobNumber, item: item),
    );
    if (added == null || !mounted) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(added is Queued ? l10n.savedOnPhone : l10n.partAdded)));
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final searching = _query.length >= kMinPartQueryLength;
    final key = (jobId: widget.jobId, query: _query);
    final async = searching ? ref.watch(catalogueSearchProvider(key)) : null;
    if (async?.value case final v?) _last = v;
    final results = async?.value ?? (async?.isLoading ?? false ? _last : null);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.addPartTitle),
        bottom: PreferredSize(
          // Grows with the text size, so the search field never overflows the bar.
          preferredSize: Size.fromHeight(MediaQuery.textScalerOf(context).scale(48) + AppSpacing.md + 12),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.md),
            child: TextField(
              key: const Key('parts.search'),
              controller: _search,
              autofocus: true,
              textInputAction: TextInputAction.search,
              onChanged: _onChanged,
              onSubmitted: (t) {
                _debounce?.cancel();
                setState(() => _query = t.trim());
              },
              decoration: InputDecoration(
                hintText: l10n.partsSearchHint,
                prefixIcon: const Icon(LucideIcons.search),
              ),
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          if (async?.isLoading ?? false) const LinearProgressIndicator(),
          Expanded(
            child: switch ((searching, async, results)) {
              (false, _, _) => EmptyState(icon: LucideIcons.search, title: l10n.partsSearchPrompt),
              (_, final a?, null) when a.hasError => ListView(
                padding: const EdgeInsets.all(AppSpacing.lg),
                children: [
                  ErrorView(error: a.error!, onRetry: () => ref.invalidate(catalogueSearchProvider(key))),
                ],
              ),
              (_, _, null) => const SizedBox.shrink(),
              (_, _, final r?) when r.items.isEmpty => EmptyState(
                icon: LucideIcons.packageSearch,
                title: l10n.partsNoResults(_query),
              ),
              (_, _, final r?) => ListView.separated(
                key: const Key('parts.results'),
                padding: const EdgeInsets.only(bottom: AppSpacing.xl).withSafeBottom(context),
                itemCount: r.items.length + 1,
                separatorBuilder: (_, i) => i == 0 ? const SizedBox.shrink() : const Divider(height: 1),
                itemBuilder: (context, i) => i == 0
                    ? (r.productLine == null
                          ? const SizedBox.shrink()
                          : Padding(
                              padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, 0),
                              child: Text(
                                l10n.partsProductLine(r.productLine!),
                                style: Theme.of(context).textTheme.labelMedium,
                              ),
                            ))
                    : _CatalogueTile(item: r.items[i - 1], onTap: () => unawaited(_pick(r.items[i - 1]))),
              ),
            },
          ),
        ],
      ),
    );
  }
}

class _CatalogueTile extends StatelessWidget {
  const _CatalogueTile({required this.item, required this.onTap});

  final CatalogueItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final muted = context.brandColors.mutedText;
    final stock = item.stock;
    return ListTile(
      key: ValueKey('parts.item.${item.id}'),
      minVerticalPadding: AppSpacing.md,
      contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      title: Text(item.name ?? item.code ?? l10n.unnamedPart),
      subtitle: Text(
        [
          ?item.code,
          if (stock != null) stock > 0 ? l10n.inStock(formatQuantity(stock)) : l10n.outOfStock,
        ].join(' · '),
        style: TextStyle(color: muted),
      ),
      trailing: Text(
        item.hasPrice ? formatKes(item.price!) : l10n.priceOnRequest,
        style: Theme.of(context).textTheme.bodyMedium,
      ),
      onTap: onTap,
    );
  }
}

/// Quantity stepper and Add. Sends the part itself so errors show in place.
class _QuantitySheet extends ConsumerStatefulWidget {
  const _QuantitySheet({required this.jobId, required this.item, this.jobNumber});

  final String jobId;
  final String? jobNumber;
  final CatalogueItem item;

  @override
  ConsumerState<_QuantitySheet> createState() => _QuantitySheetState();
}

class _QuantitySheetState extends ConsumerState<_QuantitySheet> {
  static const _max = 999;
  int _qty = 1;
  Failure? _error;

  Future<void> _add() async {
    setState(() => _error = null);
    final outcome = await ref
        .read(partsControllerProvider(widget.jobId).notifier)
        .add(widget.item, quantity: _qty, jobNumber: widget.jobNumber);
    if (!mounted || outcome == null) return;
    if (outcome case Rejected(:final failure)) {
      setState(() => _error = failure);
    } else {
      Navigator.of(context).pop(outcome);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final item = widget.item;
    final busy = ref.watch(partsControllerProvider(widget.jobId)).contains(PartsController.addKey);
    final stock = item.stock;
    final overStock = stock != null && _qty > stock;
    final error = _error;
    final fieldError = error is ValidationFailure
        ? (error.firstErrorFor('quantity') ?? error.firstErrorFor('product_id'))
        : null;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(item.name ?? item.code ?? l10n.unnamedPart, style: theme.textTheme.titleLarge),
            Text(
              [?item.code, if (item.hasPrice) formatKes(item.price!) else l10n.priceOnRequest].join(' · '),
              style: theme.textTheme.bodyMedium?.copyWith(color: context.brandColors.mutedText),
            ),
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                Expanded(child: Text(l10n.quantityLabel, style: theme.textTheme.titleSmall)),
                IconButton.outlined(
                  key: const Key('parts.qty.minus'),
                  tooltip: l10n.decreaseQuantity,
                  onPressed: busy || _qty <= 1 ? null : () => setState(() => _qty--),
                  icon: const Icon(LucideIcons.minus),
                ),
                Semantics(
                  liveRegion: true,
                  label: '${l10n.quantityLabel}: $_qty',
                  excludeSemantics: true,
                  child: SizedBox(
                    width: 56,
                    child: Text(
                      '$_qty',
                      key: const Key('parts.qty.value'),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.headlineSmall,
                    ),
                  ),
                ),
                IconButton.outlined(
                  key: const Key('parts.qty.plus'),
                  tooltip: l10n.increaseQuantity,
                  onPressed: busy || _qty >= _max ? null : () => setState(() => _qty++),
                  icon: const Icon(LucideIcons.plus),
                ),
              ],
            ),
            if (overStock) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                l10n.stockWarning(formatQuantity(stock)),
                style: theme.textTheme.bodySmall?.copyWith(color: context.statusColors.paused.foreground),
              ),
            ],
            if (error != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Icon(LucideIcons.circleAlert, size: 18, color: context.statusColors.danger.foreground),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      fieldError ?? error.message(l10n),
                      style: theme.textTheme.bodySmall?.copyWith(color: context.statusColors.danger.foreground),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: AppSpacing.lg),
            PrimaryButton(
              key: const Key('parts.addToJob'),
              label: l10n.addToJob,
              busyLabel: l10n.addingPart,
              icon: LucideIcons.plus,
              busy: busy,
              onPressed: _add,
            ),
          ],
        ),
      ),
    );
  }
}
