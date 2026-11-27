import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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
import 'package:uptimex/features/customer/application/customer_providers.dart';
import 'package:uptimex/features/customer/data/customer_api.dart';
import 'package:uptimex/features/customer/domain/customer_models.dart';
import 'package:uptimex/features/customer/presentation/customer_widgets.dart';
import 'package:uptimex/features/customer/presentation/raise_request_screen.dart';
import 'package:uptimex/l10n/app_localizations.dart';

/// Ask for an Annual Maintenance Contract on a unit (GET /equipment/{id}/amc, then
/// POST /requests type `amc`). A unit that already has one asks "change it?" first.
class AmcScreen extends ConsumerStatefulWidget {
  const AmcScreen({required this.unitId, super.key});

  final String unitId;

  @override
  ConsumerState<AmcScreen> createState() => _AmcScreenState();
}

/// The "Custom AMC" choice (no package).
const _custom = '_custom';

class _AmcScreenState extends ConsumerState<AmcScreen> {
  final _description = TextEditingController();
  AmcOptions? _options;
  Failure? _loadError;
  bool _change = false;
  String? _choice;
  bool _busy = false;
  String? _formError;
  String? _descriptionError;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  @override
  void dispose() {
    _description.dispose();
    super.dispose();
  }

  Future<void> _load({bool change = false}) async {
    setState(() {
      _loadError = null;
      _options = null;
      _change = change;
    });
    final r = await ref.read(customerApiProvider).amcOptions(widget.unitId, change: change);
    if (!mounted) return;
    setState(() {
      _options = r.valueOrNull;
      _loadError = r.failureOrNull;
      if (_options?.packages.every((p) => p.id != _choice) ?? false) _choice = null;
    });
  }

  Future<void> _submit(AppLocalizations l10n) async {
    final choice = _choice;
    setState(() {
      _formError = null;
      _descriptionError = null;
    });
    if (choice == null) {
      setState(() => _formError = l10n.amcChooseOne);
      return;
    }
    final text = _description.text.trim();
    if (choice == _custom && text.length < kDescriptionMin) {
      setState(() => _descriptionError = text.isEmpty ? l10n.raiseDescriptionRequired : l10n.raiseDescriptionShort);
      return;
    }
    setState(() => _busy = true);
    final r = await ref
        .read(customerApiProvider)
        .raiseAmc(
          widget.unitId,
          packageId: choice == _custom ? null : choice,
          description: text,
          change: _change || (_options?.changing ?? false),
        );
    if (!mounted) return;
    switch (r) {
      case Ok(:final value):
        openRaisedRequest(context, ref, value);
      case Err(:final failure):
        setState(() => _busy = false);
        switch (failure.code) {
          // The unit got an AMC meanwhile: ask again.
          case 'amc_change_required':
            await _load();
          // The package was withdrawn: list them again.
          case 'package_unavailable':
            await _load(change: _change);
        }
        if (!mounted) return;
        setState(() {
          _formError = failure.serverMessage ?? failure.message(l10n);
          if (failure case ValidationFailure(:final fieldErrors)) _descriptionError = fieldErrors['description']?.first;
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final o = _options;
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.amcTitle, maxLines: 1, overflow: TextOverflow.ellipsis),
            if (o?.unitName case final n?)
              Text(n, style: Theme.of(context).textTheme.bodySmall, maxLines: 1, overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
      body: switch ((o, _loadError)) {
        (_, final Failure e) => Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: ErrorView(
            error: e,
            onRetry: () => unawaited(_load(change: _change)),
          ),
        ),
        (null, _) => const Center(child: CircularProgressIndicator()),
        (final AmcOptions opts, _) when opts.askChange => _askChange(context, l10n, opts),
        (final AmcOptions opts, _) => _packages(context, l10n, opts),
      },
    );
  }

  String _current(AppLocalizations l10n, AmcOptions o) {
    final label = o.currentLabel ?? l10n.amcTitle;
    final end = o.currentEnd;
    return end == null ? l10n.amcHasCurrentNoDate(label) : l10n.amcHasCurrent(label, AppFormat.shortDate(end));
  }

  Widget _askChange(BuildContext context, AppLocalizations l10n, AmcOptions o) => ListView(
    key: const Key('amc.ask'),
    padding: const EdgeInsets.all(AppSpacing.lg).withSafeBottom(context),
    children: [
      StatusBanner(
        tone: BannerTone.info,
        icon: LucideIcons.shieldCheck,
        title: _current(l10n, o),
        detail: l10n.amcChangeQuestion,
      ),
      const SizedBox(height: AppSpacing.xl),
      PrimaryButton(
        key: const Key('amc.change'),
        label: l10n.amcChangeYes,
        icon: LucideIcons.refreshCw,
        onPressed: () => unawaited(_load(change: true)),
      ),
      const SizedBox(height: AppSpacing.sm),
      OutlinedButton(
        style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(AppSizes.minTap)),
        onPressed: () => Navigator.of(context).maybePop(),
        child: Text(l10n.amcChangeNo),
      ),
    ],
  );

  Widget _packages(BuildContext context, AppLocalizations l10n, AmcOptions o) {
    final theme = Theme.of(context);
    final muted = context.brandColors.mutedText;
    final online = ref.watch(customerOnlineProvider);
    final enabled = !_busy;
    Widget option(String value, Widget title, List<Widget> details) => Card(
      key: Key('amc.option.$value'),
      child: RadioListTile<String>(
        value: value,
        enabled: enabled,
        title: title,
        subtitle: details.isEmpty ? null : Column(crossAxisAlignment: CrossAxisAlignment.start, children: details),
        isThreeLine: details.length > 1,
      ),
    );
    return ListView(
      key: const Key('amc.packages'),
      padding: const EdgeInsets.all(AppSpacing.lg).withSafeBottom(context),
      children: [
        const CustomerOfflineBanner(),
        if (o.changing) ...[
          StatusBanner(tone: BannerTone.info, icon: LucideIcons.refreshCw, title: l10n.amcChanging),
          const SizedBox(height: AppSpacing.md),
        ],
        if (_formError != null) ...[
          StatusBanner(
            key: const Key('amc.error'),
            tone: BannerTone.danger,
            icon: LucideIcons.circleAlert,
            title: _formError!,
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        Text(l10n.amcPackagesTitle, style: theme.textTheme.titleMedium),
        const SizedBox(height: AppSpacing.sm),
        if (o.packages.isEmpty) Text(l10n.amcNoPackages, style: theme.textTheme.bodyMedium?.copyWith(color: muted)),
        RadioGroup<String>(
          groupValue: _choice,
          onChanged: (v) {
            if (enabled) setState(() => _choice = v);
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final p in o.packages)
                option(p.id, Text(p.name), [
                  Text(
                    [p.price, p.visits, p.duration].whereType<String>().where((s) => s.isNotEmpty).join(' · '),
                    style: theme.textTheme.bodyMedium,
                  ),
                  if (p.description case final d? when d.isNotEmpty) Text(d, style: theme.textTheme.bodySmall),
                  for (final i in p.inclusions) Text('• $i', style: theme.textTheme.bodySmall?.copyWith(color: muted)),
                ]),
              if (o.customAllowed)
                option(_custom, Text(l10n.amcCustom), [Text(l10n.amcCustomDetail, style: theme.textTheme.bodySmall)]),
            ],
          ),
        ),
        if (_choice == _custom) ...[
          const SizedBox(height: AppSpacing.md),
          TextField(
            key: const Key('amc.description'),
            controller: _description,
            enabled: enabled,
            minLines: 3,
            maxLines: 8,
            maxLength: kDescriptionMax,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: l10n.raiseDescriptionLabel,
              hintText: l10n.amcCustomHint,
              alignLabelWithHint: true,
              errorText: _descriptionError,
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.xl),
        PrimaryButton(
          key: const Key('amc.submit'),
          label: l10n.amcSubmit,
          busyLabel: l10n.raiseSending,
          icon: LucideIcons.send,
          busy: _busy,
          onPressed: online ? () => unawaited(_submit(l10n)) : null,
        ),
        if (!online) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(l10n.offlineSendDisabled, textAlign: TextAlign.center, style: theme.textTheme.bodySmall),
        ],
      ],
    );
  }
}
