import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:uptimex/core/errors/failure.dart';
import 'package:uptimex/core/errors/failure_messages.dart';
import 'package:uptimex/core/errors/result.dart';
import 'package:uptimex/core/theme/app_tokens.dart';
import 'package:uptimex/core/theme/theme_extensions.dart';
import 'package:uptimex/core/utils/insets.dart';
import 'package:uptimex/core/widgets/error_view.dart';
import 'package:uptimex/core/widgets/primary_button.dart';
import 'package:uptimex/core/widgets/section_card.dart';
import 'package:uptimex/core/widgets/status_banner.dart';
import 'package:uptimex/core/widgets/unsaved_changes_guard.dart';
import 'package:uptimex/features/auth/application/auth_controller.dart';
import 'package:uptimex/features/customer/application/customer_providers.dart';
import 'package:uptimex/features/customer/data/customer_api.dart';
import 'package:uptimex/features/customer/domain/customer_models.dart';
import 'package:uptimex/features/customer/presentation/customer_widgets.dart';
import 'package:uptimex/features/customer/presentation/raise_request_screen.dart';
import 'package:uptimex/l10n/app_localizations.dart';
import 'package:uptimex/router.dart';

/// Most of one part per order line (the server's limit).
const kMaxPartQty = 9999;

/// What is being ordered from the catalogue.
enum OrderKind {
  /// Spare parts by product line (POST /requests, `by_line=1`).
  parts,

  /// Units (machines): by product line, or on a unit ("another one like this").
  units,
}

/// Order from the catalogue: pick a product line, search (code or name, no prices),
/// set quantities, add a note, and send. Used for spare parts by line, units by
/// line, and units on a unit.
class OrderPartsScreen extends ConsumerStatefulWidget {
  const OrderPartsScreen({this.asTab = false, this.kind = OrderKind.parts, this.unitId, super.key});

  /// Shown as the second tab (customers with no equipment), not pushed.
  final bool asTab;
  final OrderKind kind;

  /// Units on this unit; null: by product line.
  final String? unitId;

  @override
  ConsumerState<OrderPartsScreen> createState() => _OrderPartsScreenState();
}

class _OrderPartsScreenState extends ConsumerState<OrderPartsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _search = TextEditingController();
  final _notes = TextEditingController();
  late final TextEditingController _contactName;
  late final TextEditingController _contactPhone;
  Timer? _debounce;

  String? _line;
  List<OrderItem> _items = const [];
  DateTime? _date;

  /// Units on a unit: "another one like this unit", until a model is added.
  bool _sameAsUnit = true;
  int _sameQty = 1;

  String _query = '';
  List<PartHit> _hits = const [];
  bool _searching = false;
  Failure? _searchError;

  bool _busy = false;
  String? _formError;
  Map<String, String> _fieldErrors = const {};

  bool get _units => widget.kind == OrderKind.units;
  bool get _onUnit => _units && widget.unitId != null;
  int get _maxItems => _units ? kMaxOrderUnits : kMaxOrderParts;
  int get _maxQty => _units ? kMaxUnitQty : kMaxPartQty;

  @override
  void initState() {
    super.initState();
    final auth = ref.read(authControllerProvider);
    final account = auth is CustomerSignedIn ? auth.account : null;
    _contactName = TextEditingController(text: account?.name ?? '');
    _contactPhone = TextEditingController(text: account?.phone ?? '');
    _initialContact = (_contactName.text, _contactPhone.text);
  }

  late final (String, String) _initialContact;

  /// A cart, notes or visit details that back would throw away.
  bool get _dirty =>
      !_busy &&
      (_items.isNotEmpty ||
          _notes.text.trim().isNotEmpty ||
          _date != null ||
          (_contactName.text, _contactPhone.text) != _initialContact);

  @override
  void dispose() {
    _debounce?.cancel();
    for (final c in [_search, _notes, _contactName, _contactPhone]) {
      c.dispose();
    }
    super.dispose();
  }

  void _onSearch(String q) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () => unawaited(_runSearch(q.trim())));
  }

  Future<void> _runSearch(String q) async {
    final line = _line;
    if (!mounted || line == null) return;
    setState(() {
      _query = q;
      _searchError = null;
      _searching = q.length >= 2;
      if (q.length < 2) _hits = const [];
    });
    if (q.length < 2) return;
    final api = ref.read(customerApiProvider);
    final r = _units ? await api.unitsSearch(line, q) : await api.partsSearch(line, q);
    if (!mounted || q != _query) return; // a newer search is on its way
    setState(() {
      _searching = false;
      _hits = r.valueOrNull ?? const [];
      _searchError = r.failureOrNull;
    });
  }

  void _add(PartHit h) {
    if (_items.any((i) => i.code == h.code) || _items.length >= _maxItems) return;
    setState(() {
      _items = [..._items, OrderItem(code: h.code, name: h.name)];
      _fieldErrors = {..._fieldErrors}
        ..remove('parts')
        ..remove('units');
    });
  }

  void _setQty(OrderItem item, int qty) => setState(() {
    _items = qty < 1
        ? _items.where((i) => i.code != item.code).toList()
        : [for (final i in _items) i.code == item.code ? i.withQty(qty.clamp(1, _maxQty)) : i];
  });

  Future<void> _submit(AppLocalizations l10n, EquipmentDetail? unit) async {
    setState(() {
      _formError = null;
      _fieldErrors = const {};
    });
    final notes = _notes.text.trim();
    final formOk = _formKey.currentState?.validate() ?? false;
    final sameUnit = _onUnit && _sameAsUnit && _items.isEmpty;
    if (_items.isEmpty && !sameUnit && notes.length < kDescriptionMin) {
      setState(() => _formError = _units ? l10n.unitsNeedsSomething : l10n.orderNeedsSomething);
      return;
    }
    final line = _line;
    if (!formOk || line == null || _busy) return;
    FocusScope.of(context).unfocus();
    setState(() => _busy = true);
    final api = ref.read(customerApiProvider);
    final result = _units
        ? await api.orderUnits(
            UnitsOrderDraft(
              productLine: line,
              equipmentId: widget.unitId,
              items: _items,
              sameAsUnit: sameUnit,
              defaultCode: unit?.unitsDefaultCode,
              sameQty: _sameQty,
              description: notes,
              preferredDate: _date,
              contactName: _contactName.text,
              contactPhone: _contactPhone.text,
            ),
          )
        : await api.orderParts(
            PartsOrderDraft(
              productLine: line,
              items: _items,
              description: notes,
              preferredDate: _date,
              contactName: _contactName.text,
              contactPhone: _contactPhone.text,
            ),
          );
    if (!mounted) return;
    switch (result) {
      case Ok(:final value):
        if (widget.asTab) {
          refreshCustomerLists(ref);
          setState(() {
            _busy = false;
            _items = const [];
            _notes.clear();
          });
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(value.message ?? l10n.requestMessageSent)));
          unawaited(context.push(AppRoutes.customerRequest(value.request.summary.id)));
        } else {
          openRaisedRequest(context, ref, value);
        }
      case Err(:final failure):
        setState(() {
          _busy = false;
          if (failure is ValidationFailure && failure.fieldErrors.isNotEmpty) {
            _fieldErrors = {for (final e in failure.fieldErrors.entries) e.key: e.value.first};
          }
          // Refusals (`parts_not_in_catalogue`, `units_missing`, `type_unavailable` ...) say what to do.
          _formError = failure.serverMessage ?? failure.message(l10n);
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final me = ref.watch(customerMeProvider);
    final unitAsync = widget.unitId == null ? null : ref.watch(unitProvider(widget.unitId!));
    final unit = unitAsync?.value;
    final online = ref.watch(customerOnlineProvider);
    final lines = _onUnit ? (unit?.unitLines ?? const <String>[]) : (me.value?.orderLines ?? const <String>[]);
    if (_line == null && lines.isNotEmpty) _line = lines.first;
    final title = _units ? (_onUnit ? l10n.unitsSameAsThis : l10n.navOrderUnits) : l10n.navOrderParts;
    final allowed = switch (widget.kind) {
      OrderKind.parts => me.value?.canOrderParts ?? false,
      OrderKind.units when _onUnit => unit?.unitsAvailable ?? false,
      OrderKind.units => me.value?.quickLinks.any((q) => q.type == 'units') ?? false,
    };
    final loading = me.value == null || (_onUnit && unit == null);
    final error = me.error ?? unitAsync?.error;

    return UnsavedChangesGuard(
      isDirty: () => _dirty,
      child: Scaffold(
        appBar: AppBar(
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_onUnit ? l10n.navOrderUnits : title, maxLines: 1, overflow: TextOverflow.ellipsis),
              if (unit?.unit.name case final n?)
                Text(n, style: Theme.of(context).textTheme.bodySmall, maxLines: 1, overflow: TextOverflow.ellipsis),
            ],
          ),
        ),
        body: switch ((loading, error)) {
          (true, final Object e) => Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: ErrorView(
              error: e,
              onRetry: () {
                ref.invalidate(customerMeProvider);
                if (widget.unitId case final id?) ref.invalidate(unitProvider(id));
              },
            ),
          ),
          (true, _) => const Center(child: CircularProgressIndicator()),
          _ when !allowed || lines.isEmpty => Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: StatusBanner(
              tone: BannerTone.neutral,
              icon: LucideIcons.package,
              title: lines.isEmpty ? l10n.orderNoLines : l10n.orderUnavailable,
            ),
          ),
          _ => _form(context, l10n, lines, online, unit),
        },
      ),
    );
  }

  Widget _form(BuildContext context, AppLocalizations l10n, List<String> lines, bool online, EquipmentDetail? unit) {
    final theme = Theme.of(context);
    final muted = context.brandColors.mutedText;
    final enabled = !_busy;
    final picked = {for (final i in _items) i.code};
    final showSame = _onUnit && _items.isEmpty;
    return Form(
      key: _formKey,
      child: ListView(
        key: const Key('order.body'),
        padding: const EdgeInsets.all(AppSpacing.lg).withSafeBottom(context),
        children: [
          const CustomerOfflineBanner(),
          if (_formError != null) ...[
            StatusBanner(
              key: const Key('order.error'),
              tone: BannerTone.danger,
              icon: LucideIcons.circleAlert,
              title: _formError!,
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          DropdownButtonFormField<String>(
            key: const Key('order.line'),
            initialValue: _line,
            isExpanded: true,
            decoration: InputDecoration(labelText: l10n.orderLineLabel, errorText: _fieldErrors['product_line']),
            items: [for (final l in lines) DropdownMenuItem(value: l, child: Text(l))],
            onChanged: !enabled || _items.isNotEmpty
                // Items belong to one line: changing it would leave them behind.
                ? null
                : (v) => setState(() {
                    _line = v;
                    _hits = const [];
                    _search.clear();
                  }),
          ),
          const SizedBox(height: AppSpacing.md),
          TextField(
            key: const Key('order.search'),
            controller: _search,
            enabled: enabled && online,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: _units ? l10n.unitsSearchHint : l10n.orderSearchHint,
              prefixIcon: const Icon(LucideIcons.search, size: 20),
              suffixIcon: _searching
                  ? const Padding(
                      padding: EdgeInsets.all(AppSpacing.md),
                      child: SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2)),
                    )
                  : null,
            ),
            onChanged: _onSearch,
          ),
          if (_query.isNotEmpty && _query.length < 2)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xs),
              child: Text(l10n.orderSearchMin, style: theme.textTheme.bodySmall?.copyWith(color: muted)),
            )
          else if (_searchError case final e?)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xs),
              child: Text(e.serverMessage ?? e.message(l10n), style: theme.textTheme.bodySmall),
            )
          else if (_query.length >= 2 && !_searching && _hits.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xs),
              child: Text(l10n.orderNoHits, style: theme.textTheme.bodySmall?.copyWith(color: muted)),
            ),
          for (final h in _hits)
            ListTile(
              key: Key('order.hit.${h.code}'),
              contentPadding: EdgeInsets.zero,
              minTileHeight: AppSizes.minTap,
              title: Text(h.name),
              subtitle: Text(h.code),
              trailing: picked.contains(h.code)
                  ? Text(l10n.orderAdded, style: theme.textTheme.labelMedium?.copyWith(color: muted))
                  : TextButton.icon(
                      onPressed: enabled && _items.length < _maxItems ? () => _add(h) : null,
                      icon: const Icon(LucideIcons.plus, size: 18),
                      label: Text(l10n.orderAdd),
                    ),
            ),
          const SizedBox(height: AppSpacing.lg),
          SectionCard(
            key: const Key('order.picked'),
            title: _units ? l10n.unitsPickedTitle : l10n.orderPickedTitle,
            icon: _units ? LucideIcons.truck : LucideIcons.package,
            children: [
              if (showSame) ...[
                CheckboxListTile(
                  key: const Key('order.sameAsUnit'),
                  contentPadding: EdgeInsets.zero,
                  value: _sameAsUnit,
                  onChanged: enabled ? (v) => setState(() => _sameAsUnit = v ?? false) : null,
                  title: Text(l10n.unitsSameAsThis),
                  subtitle: Text(unit?.unitsDefaultName ?? unit?.unit.name ?? ''),
                ),
                if (_sameAsUnit)
                  _QtyRow(
                    label: unit?.unitsDefaultName ?? unit?.unit.name ?? '',
                    code: unit?.unitsDefaultCode,
                    qty: _sameQty,
                    max: _maxQty,
                    enabled: enabled,
                    allowRemove: false,
                    onQty: (q) => setState(() => _sameQty = q.clamp(1, _maxQty)),
                  ),
                Text(l10n.unitsReplacesDefault, style: theme.textTheme.bodySmall?.copyWith(color: muted)),
              ] else if (_items.isEmpty)
                Text(
                  _units ? l10n.unitsNoneYet : l10n.orderNoneYet,
                  style: theme.textTheme.bodyMedium?.copyWith(color: muted),
                ),
              for (final i in _items)
                _QtyRow(
                  key: Key('order.item.${i.code}'),
                  label: i.name,
                  code: i.code,
                  qty: i.qty,
                  max: _maxQty,
                  enabled: enabled,
                  onQty: (q) => _setQty(i, q),
                ),
              if (_items.length >= _maxItems)
                Text(
                  _units ? l10n.unitsMax(_maxItems) : l10n.orderMaxParts(_maxItems),
                  style: theme.textTheme.bodySmall,
                ),
              if (_fieldErrors['parts'] ?? _fieldErrors['units'] case final e?)
                Text(e, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error)),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          TextFormField(
            key: const Key('order.notes'),
            controller: _notes,
            enabled: enabled,
            minLines: 2,
            maxLines: 6,
            maxLength: kDescriptionMax,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: l10n.orderNoteLabel,
              hintText: l10n.orderNoteHint,
              alignLabelWithHint: true,
              errorText: _fieldErrors['description'],
            ),
            validator: (v) {
              final t = v?.trim() ?? '';
              return t.isNotEmpty && t.length < kDescriptionMin ? l10n.raiseDescriptionShort : null;
            },
          ),
          const SizedBox(height: AppSpacing.md),
          VisitDetailsFields(
            date: _date,
            onDate: (d) => setState(() => _date = d),
            contactName: _contactName,
            contactPhone: _contactPhone,
            enabled: enabled,
            errors: _fieldErrors,
          ),
          const SizedBox(height: AppSpacing.xl),
          PrimaryButton(
            key: const Key('order.submit'),
            label: l10n.raiseSubmit,
            busyLabel: l10n.raiseSending,
            icon: LucideIcons.send,
            busy: _busy,
            onPressed: online ? () => unawaited(_submit(l10n, unit)) : null,
          ),
          if (!online) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(l10n.offlineSendDisabled, textAlign: TextAlign.center, style: theme.textTheme.bodySmall),
          ],
        ],
      ),
    );
  }
}

/// One line of the order: name, code, and a quantity stepper (minus removes at 1).
class _QtyRow extends StatelessWidget {
  const _QtyRow({
    required this.label,
    required this.qty,
    required this.max,
    required this.enabled,
    required this.onQty,
    this.code,
    this.allowRemove = true,
    super.key,
  });

  final String label;
  final String? code;
  final int qty;
  final int max;
  final bool enabled;
  final bool allowRemove;
  final ValueChanged<int> onQty;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final atOne = qty == 1;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: theme.textTheme.bodyMedium),
              if (code case final c?)
                Text(c, style: theme.textTheme.bodySmall?.copyWith(color: context.brandColors.mutedText)),
            ],
          ),
        ),
        IconButton(
          tooltip: atOne && allowRemove ? l10n.removeAction : l10n.quantityLabel,
          onPressed: enabled && (allowRemove || !atOne) ? () => onQty(qty - 1) : null,
          icon: Icon(atOne && allowRemove ? LucideIcons.trash2 : LucideIcons.minus, size: 20),
        ),
        Semantics(
          label: l10n.quantityValue('$qty'),
          child: ExcludeSemantics(child: Text('$qty', style: theme.textTheme.titleSmall)),
        ),
        IconButton(
          tooltip: l10n.quantityLabel,
          onPressed: enabled && qty < max ? () => onQty(qty + 1) : null,
          icon: const Icon(LucideIcons.plus, size: 20),
        ),
      ],
    );
  }
}
