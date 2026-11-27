import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:uptimex/core/errors/failure.dart';
import 'package:uptimex/core/errors/failure_messages.dart';
import 'package:uptimex/core/errors/result.dart';
import 'package:uptimex/core/theme/app_tokens.dart';
import 'package:uptimex/core/theme/theme_extensions.dart';
import 'package:uptimex/core/utils/formatters.dart';
import 'package:uptimex/core/utils/insets.dart';
import 'package:uptimex/core/widgets/error_view.dart';
import 'package:uptimex/core/widgets/primary_button.dart';
import 'package:uptimex/core/widgets/status_banner.dart';
import 'package:uptimex/core/widgets/unsaved_changes_guard.dart';
import 'package:uptimex/features/auth/application/auth_controller.dart';
import 'package:uptimex/features/customer/application/customer_providers.dart';
import 'package:uptimex/features/customer/data/customer_api.dart';
import 'package:uptimex/features/customer/domain/customer_models.dart';
import 'package:uptimex/features/customer/presentation/customer_widgets.dart';
import 'package:uptimex/l10n/app_localizations.dart';
import 'package:uptimex/router.dart';

/// Server limits shared by the request forms.
const kDescriptionMin = 10;
const kDescriptionMax = 2000;
final kPhonePattern = RegExp(r'^[0-9 +()\-]{7,30}$');

/// After POST /requests: says what the server said and opens the request (the new
/// one, or the one already open for that unit and type).
void openRaisedRequest(BuildContext context, WidgetRef ref, RaiseResult r) {
  final l10n = AppLocalizations.of(context);
  refreshCustomerLists(ref);
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(r.message ?? l10n.requestMessageSent)));
  context.pushReplacement(AppRoutes.customerRequest(r.request.summary.id));
}

/// Preferred date (today or later), contact name and phone: shared by both forms.
class VisitDetailsFields extends StatelessWidget {
  const VisitDetailsFields({
    required this.date,
    required this.onDate,
    required this.contactName,
    required this.contactPhone,
    required this.enabled,
    this.errors = const {},
    super.key,
  });

  final DateTime? date;
  final ValueChanged<DateTime?> onDate;
  final TextEditingController contactName;
  final TextEditingController contactPhone;
  final bool enabled;
  final Map<String, String> errors;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InputDecorator(
          decoration: InputDecoration(
            labelText: l10n.raisePreferredDate,
            errorText: errors['preferred_date'],
            suffixIcon: date == null
                ? null
                : IconButton(
                    tooltip: l10n.raiseClearDate,
                    icon: const Icon(LucideIcons.x, size: 18),
                    onPressed: enabled ? () => onDate(null) : null,
                  ),
          ),
          child: TextButton.icon(
            key: const Key('raise.date'),
            style: TextButton.styleFrom(
              alignment: Alignment.centerLeft,
              minimumSize: const Size.fromHeight(AppSizes.minTap),
            ),
            onPressed: !enabled
                ? null
                : () async {
                    final now = DateUtils.dateOnly(DateTime.now());
                    final picked = await showDatePicker(
                      context: context,
                      firstDate: now,
                      lastDate: now.add(const Duration(days: 365)),
                      initialDate: date ?? now,
                    );
                    if (picked != null) onDate(picked);
                  },
            icon: const Icon(LucideIcons.calendar, size: 18),
            label: Text(date == null ? l10n.raisePickDate : AppFormat.shortDate(date!)),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        TextFormField(
          key: const Key('raise.contactName'),
          controller: contactName,
          enabled: enabled,
          textCapitalization: TextCapitalization.words,
          inputFormatters: [LengthLimitingTextInputFormatter(120)],
          decoration: InputDecoration(labelText: l10n.raiseContactName, errorText: errors['contact_name']),
        ),
        const SizedBox(height: AppSpacing.md),
        TextFormField(
          key: const Key('raise.contactPhone'),
          controller: contactPhone,
          enabled: enabled,
          keyboardType: TextInputType.phone,
          inputFormatters: [LengthLimitingTextInputFormatter(30)],
          decoration: InputDecoration(labelText: l10n.raiseContactPhone, errorText: errors['contact_phone']),
          validator: (v) {
            final t = v?.trim() ?? '';
            return t.isEmpty || kPhonePattern.hasMatch(t) ? null : l10n.raisePhoneInvalid;
          },
        ),
      ],
    );
  }
}

/// Raise a service, repair, breakdown or spare-parts request on a unit.
class RaiseRequestScreen extends ConsumerStatefulWidget {
  const RaiseRequestScreen({required this.unitId, required this.type, super.key});

  final String unitId;
  final String type;

  @override
  ConsumerState<RaiseRequestScreen> createState() => _RaiseRequestScreenState();
}

class _RaiseRequestScreenState extends ConsumerState<RaiseRequestScreen> {
  final _formKey = GlobalKey<FormState>();
  final _description = TextEditingController();
  late final TextEditingController _contactName;
  late final TextEditingController _contactPhone;
  DateTime? _date;
  bool _machineDown = false;
  String? _billing;

  /// The server asked for a billing choice the unit page didn't (its AMC changed).
  bool _forceBilling = false;
  bool _busy = false;
  String? _formError;
  Map<String, String> _fieldErrors = const {};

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

  /// Anything typed or chosen that back would throw away.
  bool get _dirty =>
      !_busy &&
      (_description.text.trim().isNotEmpty ||
          _billing != null ||
          _machineDown ||
          _date != null ||
          (_contactName.text, _contactPhone.text) != _initialContact);

  @override
  void dispose() {
    for (final c in [_description, _contactName, _contactPhone]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit(RequestTypeCard card) async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _formError = null;
      _fieldErrors = const {};
    });
    final asksBilling = card.asksBilling || _forceBilling;
    final formOk = _formKey.currentState?.validate() ?? false;
    if (asksBilling && _billing == null) {
      setState(() => _fieldErrors = {'billing': l10n.raiseBillingRequired});
    }
    if (!formOk || (asksBilling && _billing == null) || _busy) return;

    FocusScope.of(context).unfocus();
    setState(() => _busy = true);
    final result = await ref
        .read(customerApiProvider)
        .raiseOnUnit(
          UnitRequestDraft(
            equipmentId: widget.unitId,
            type: card.key,
            description: _description.text,
            billing: asksBilling ? _billing : null,
            machineDown: _machineDown,
            preferredDate: _date,
            contactName: _contactName.text,
            contactPhone: _contactPhone.text,
          ),
        );
    if (!mounted) return;
    switch (result) {
      case Ok(:final value):
        openRaisedRequest(context, ref, value);
      case Err(:final failure):
        setState(() {
          _busy = false;
          _applyFailure(failure, l10n);
        });
    }
  }

  void _applyFailure(Failure failure, AppLocalizations l10n) {
    final message = failure.serverMessage ?? failure.message(l10n);
    switch (failure.code) {
      case 'billing_choice_required':
        // The unit is on an AMC now: ask, then send again.
        _forceBilling = true;
        _fieldErrors = {'billing': message};
        return;
      case 'billing_not_covered':
        // No active AMC any more: it can only be a paid service.
        _billing = 'paid';
        _forceBilling = true;
        _formError = message;
        return;
    }
    if (failure is ValidationFailure && failure.fieldErrors.isNotEmpty) {
      _fieldErrors = {for (final e in failure.fieldErrors.entries) e.key: e.value.first};
      const shown = {'description', 'billing', 'preferred_date', 'contact_name', 'contact_phone'};
      if (!_fieldErrors.keys.any(shown.contains)) _formError = message;
      return;
    }
    _formError = message;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final unit = ref.watch(unitProvider(widget.unitId));
    final online = ref.watch(customerOnlineProvider);
    final card = unit.value?.requestTypes.where((t) => t.key == widget.type).firstOrNull;

    if (card == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: unit.hasError
              ? ErrorView(error: unit.error!, onRetry: () => ref.invalidate(unitProvider(widget.unitId)))
              : (unit.isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : StatusBanner(
                        tone: BannerTone.warning,
                        icon: LucideIcons.triangleAlert,
                        title: l10n.requestTypeLater,
                      )),
        ),
      );
    }

    final theme = Theme.of(context);
    final asksBilling = card.asksBilling || _forceBilling;
    final enabled = !_busy;
    return UnsavedChangesGuard(
      isDirty: () => _dirty,
      child: Scaffold(
        appBar: AppBar(
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.raiseTitle(card.label), maxLines: 1, overflow: TextOverflow.ellipsis),
              if (unit.value?.unit.name case final n?)
                Text(n, style: theme.textTheme.bodySmall, maxLines: 1, overflow: TextOverflow.ellipsis),
            ],
          ),
        ),
        body: Form(
          key: _formKey,
          child: ListView(
            key: const Key('raise.body'),
            padding: const EdgeInsets.all(AppSpacing.lg).withSafeBottom(context),
            children: [
              const CustomerOfflineBanner(),
              if (_formError != null) ...[
                StatusBanner(
                  key: const Key('raise.error'),
                  tone: BannerTone.danger,
                  icon: LucideIcons.circleAlert,
                  title: _formError!,
                ),
                const SizedBox(height: AppSpacing.md),
              ],
              if (card.hint case final h? when h.isNotEmpty) ...[
                Text(h, style: theme.textTheme.bodyMedium?.copyWith(color: context.brandColors.mutedText)),
                const SizedBox(height: AppSpacing.lg),
              ],
              TextFormField(
                key: const Key('raise.description'),
                controller: _description,
                enabled: enabled,
                minLines: 4,
                maxLines: 10,
                maxLength: kDescriptionMax,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  labelText: l10n.raiseDescriptionLabel,
                  hintText: l10n.raiseDescriptionHint,
                  alignLabelWithHint: true,
                  errorText: _fieldErrors['description'],
                  errorMaxLines: 3,
                ),
                validator: (v) {
                  final t = v?.trim() ?? '';
                  if (t.isEmpty) return l10n.raiseDescriptionRequired;
                  if (t.length < kDescriptionMin) return l10n.raiseDescriptionShort;
                  return null;
                },
              ),
              if (card.isRepair)
                SwitchListTile(
                  key: const Key('raise.machineDown'),
                  contentPadding: EdgeInsets.zero,
                  value: _machineDown,
                  onChanged: enabled ? (v) => setState(() => _machineDown = v) : null,
                  title: Text(l10n.raiseMachineDown),
                  subtitle: Text(l10n.raiseMachineDownHint),
                ),
              if (asksBilling) ...[
                const SizedBox(height: AppSpacing.lg),
                Text(l10n.raiseBillingTitle, style: theme.textTheme.titleSmall),
                const SizedBox(height: AppSpacing.sm),
                SegmentedButton<String>(
                  key: const Key('raise.billing'),
                  emptySelectionAllowed: true,
                  showSelectedIcon: false,
                  segments: [
                    ButtonSegment(
                      value: 'amc',
                      icon: const Icon(LucideIcons.shieldCheck, size: 18),
                      label: Text(l10n.raiseBillingAmc),
                    ),
                    ButtonSegment(
                      value: 'paid',
                      icon: const Icon(LucideIcons.receipt, size: 18),
                      label: Text(l10n.raiseBillingPaid),
                    ),
                  ],
                  selected: {?_billing},
                  onSelectionChanged: enabled
                      ? (s) => setState(() {
                          _billing = s.firstOrNull;
                          _fieldErrors = {..._fieldErrors}..remove('billing');
                        })
                      : null,
                ),
                if (_fieldErrors['billing'] case final e?)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.xs),
                    child: Text(
                      e,
                      key: const Key('raise.billingError'),
                      style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error),
                    ),
                  ),
              ],
              const SizedBox(height: AppSpacing.lg),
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
                key: const Key('raise.submit'),
                label: l10n.raiseSubmit,
                busyLabel: l10n.raiseSending,
                icon: LucideIcons.send,
                busy: _busy,
                onPressed: online ? () => unawaited(_submit(card)) : null,
              ),
              if (!online) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(l10n.offlineSendDisabled, textAlign: TextAlign.center, style: theme.textTheme.bodySmall),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
