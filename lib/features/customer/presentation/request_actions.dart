import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:uptimex/core/errors/failure.dart';
import 'package:uptimex/core/errors/failure_messages.dart';
import 'package:uptimex/core/errors/result.dart';
import 'package:uptimex/core/state/cached_then_fresh.dart';
import 'package:uptimex/core/theme/app_tokens.dart';
import 'package:uptimex/core/theme/theme_extensions.dart';
import 'package:uptimex/core/utils/insets.dart';
import 'package:uptimex/core/widgets/empty_state.dart';
import 'package:uptimex/core/widgets/error_view.dart';
import 'package:uptimex/core/widgets/primary_button.dart';
import 'package:uptimex/core/widgets/status_banner.dart';
import 'package:uptimex/core/widgets/unsaved_changes_guard.dart';
import 'package:uptimex/features/customer/application/customer_providers.dart';
import 'package:uptimex/features/customer/data/customer_api.dart';
import 'package:uptimex/features/customer/domain/customer_models.dart';
import 'package:uptimex/features/customer/presentation/attachments.dart';
import 'package:uptimex/features/customer/presentation/customer_widgets.dart';
import 'package:uptimex/features/customer/presentation/raise_request_screen.dart' show kPhonePattern;
import 'package:uptimex/l10n/app_localizations.dart';
import 'package:uptimex/router.dart';

enum DocumentAction {
  /// POST /requests/{id}/confirm-order: note and LPO optional.
  confirmOrder,

  /// POST /requests/{id}/accept-proposal: the signed proposal is required.
  acceptProposal,
}

/// Opens the sheet for [action]. On success the request on screen is replaced by the
/// one the server returns, and the server's thank-you is shown.
Future<void> showDocumentActionSheet(BuildContext context, RequestDetail request, DocumentAction action) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      // A drag would close it without asking; back and the barrier ask first (below).
      enableDrag: false,
      builder: (_) => _DocumentActionSheet(request: request, action: action),
    );

class _DocumentActionSheet extends ConsumerStatefulWidget {
  const _DocumentActionSheet({required this.request, required this.action});

  final RequestDetail request;
  final DocumentAction action;

  @override
  ConsumerState<_DocumentActionSheet> createState() => _DocumentActionSheetState();
}

class _DocumentActionSheetState extends ConsumerState<_DocumentActionSheet> {
  final _note = TextEditingController();
  List<Attachment> _files = const [];
  bool _busy = false;
  String? _error;

  bool get _accept => widget.action == DocumentAction.acceptProposal;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _send(AppLocalizations l10n) async {
    if (_accept && _files.isEmpty) {
      setState(() => _error = l10n.proposalNeedsFile);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    final api = ref.read(customerApiProvider);
    final id = widget.request.summary.id;
    final r = _accept
        ? await api.acceptProposal(id, attachments: _files, note: _note.text)
        : await api.confirmOrder(id, attachments: _files, note: _note.text);
    if (!mounted) return;
    switch (r) {
      case Ok(:final value):
        ref.read(requestDetailProvider(id).notifier).show(value);
        refreshCustomerLists(ref);
        final messenger = ScaffoldMessenger.of(context);
        Navigator.of(context).pop();
        messenger.showSnackBar(SnackBar(content: Text(l10n.requestMessageSent)));
      case Err(:final failure):
        setState(() {
          _busy = false;
          _error = switch (failure) {
            ValidationFailure(:final fieldErrors) when fieldErrors.isNotEmpty => fieldErrors.values.first.first,
            _ => failure.serverMessage ?? failure.message(l10n),
          };
        });
        // `nothing_to_confirm` / `nothing_to_accept`: the request moved on.
        if (failure.code case 'nothing_to_confirm' || 'nothing_to_accept') {
          unawaited(ref.read(requestDetailProvider(widget.request.summary.id).notifier).refresh());
        }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final online = ref.watch(customerOnlineProvider);
    final enabled = !_busy;
    return UnsavedChangesGuard(
      isDirty: () => !_busy && (_note.text.trim().isNotEmpty || _files.isNotEmpty),
      child: Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
        child: SafeArea(
          child: ListView(
            key: Key('action.${widget.action.name}'),
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.lg),
            children: [
              Text(_accept ? l10n.proposalAcceptTitle : l10n.quoteConfirmTitle, style: theme.textTheme.titleLarge),
              const SizedBox(height: AppSpacing.sm),
              Text(_accept ? l10n.proposalAcceptBody : l10n.quoteConfirmBody, style: theme.textTheme.bodyMedium),
              const SizedBox(height: AppSpacing.lg),
              if (_error != null) ...[
                StatusBanner(
                  key: const Key('action.error'),
                  tone: BannerTone.danger,
                  icon: LucideIcons.circleAlert,
                  title: _error!,
                ),
                const SizedBox(height: AppSpacing.md),
              ],
              AttachmentsField(
                files: _files,
                limits: widget.request.filesAllowed,
                enabled: enabled,
                onChanged: (f) => setState(() => _files = f),
                onError: (e) => setState(() => _error = e),
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                key: const Key('action.note'),
                controller: _note,
                enabled: enabled,
                minLines: 2,
                maxLines: 5,
                maxLength: 1000,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(labelText: l10n.noteLabel, alignLabelWithHint: true),
              ),
              const SizedBox(height: AppSpacing.md),
              PrimaryButton(
                key: const Key('action.send'),
                label: _accept ? l10n.proposalAcceptAction : l10n.quoteConfirmAction,
                busyLabel: l10n.requestSending,
                icon: _accept ? LucideIcons.fileSignature : LucideIcons.fileCheck,
                busy: _busy,
                onPressed: online ? () => unawaited(_send(l10n)) : null,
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

final FutureProvider<FeedbackOptions> feedbackOptionsProvider = FutureProvider.autoDispose<FeedbackOptions>(
  (ref) async => unwrapResult(await ref.watch(customerApiProvider).feedbackOptions()),
);

/// Rate a finished request (once): rating, phone, branch, topic, compliment or complaint.
class FeedbackScreen extends ConsumerStatefulWidget {
  const FeedbackScreen({required this.requestId, super.key});

  final String requestId;

  @override
  ConsumerState<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends ConsumerState<FeedbackScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phone = TextEditingController();
  final _compliment = TextEditingController();
  final _complaint = TextEditingController();
  bool _phoneFilled = false;
  int? _rating;
  String? _branch;
  String? _classification;
  bool _hasCompliment = false;
  bool _hasComplaint = false;
  bool _busy = false;
  String? _error;
  bool _ratingMissing = false;

  @override
  void dispose() {
    for (final c in [_phone, _compliment, _complaint]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _send(AppLocalizations l10n) async {
    final formOk = _formKey.currentState?.validate() ?? false;
    setState(() {
      _ratingMissing = _rating == null;
      _error = null;
    });
    if (!formOk || _rating == null || _busy) return;
    setState(() => _busy = true);
    final r = await ref
        .read(customerApiProvider)
        .giveFeedback(
          widget.requestId,
          FeedbackDraft(
            phone: _phone.text,
            branch: _branch!,
            classificationId: _classification!,
            rating: _rating!,
            compliment: _hasCompliment,
            complimentText: _compliment.text,
            complaint: _hasComplaint,
            complaintText: _complaint.text,
          ),
        );
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    void leave() {
      if (Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      } else {
        context.go(AppRoutes.customerRequest(widget.requestId));
      }
    }

    switch (r) {
      case Ok(:final value):
        unawaited(ref.read(requestDetailProvider(widget.requestId).notifier).refresh());
        unawaited(ref.read(overviewProvider.notifier).refresh());
        leave();
        messenger.showSnackBar(SnackBar(content: Text(value ?? l10n.feedbackGiven)));
      case Err(:final failure) when failure.code == 'already_given':
        unawaited(ref.read(requestDetailProvider(widget.requestId).notifier).refresh());
        leave();
        messenger.showSnackBar(SnackBar(content: Text(failure.serverMessage ?? l10n.feedbackGiven)));
      case Err(:final failure):
        setState(() {
          _busy = false;
          _error = switch (failure) {
            ValidationFailure(:final fieldErrors) when fieldErrors.isNotEmpty => fieldErrors.values.first.first,
            _ => failure.serverMessage ?? failure.message(l10n),
          };
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final options = ref.watch(feedbackOptionsProvider);
    if (options.value case final o? when !_phoneFilled) {
      _phoneFilled = true;
      _phone.text = o.defaultPhone;
    }
    return UnsavedChangesGuard(
      isDirty: () =>
          !_busy &&
          (_rating != null ||
              _hasCompliment ||
              _hasComplaint ||
              _compliment.text.trim().isNotEmpty ||
              _complaint.text.trim().isNotEmpty),
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.feedbackTitle)),
        body: switch (options) {
          // The server only accepts a branch and a topic from these lists, so with
          // either one empty the form could never be sent.
          AsyncValue(value: final o?) when o.branches.isEmpty || o.classifications.isEmpty => EmptyState(
            key: const Key('feedback.unavailable'),
            icon: LucideIcons.messageSquareOff,
            title: l10n.feedbackUnavailable,
            detail: l10n.feedbackUnavailableDetail,
            action: OutlinedButton(
              onPressed: () => ref.invalidate(feedbackOptionsProvider),
              child: Text(l10n.feedbackTryAgain),
            ),
          ),
          AsyncValue(value: final o?) => _form(context, l10n, o),
          AsyncValue(error: final e?) => Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: ErrorView(
              error: e,
              title: l10n.feedbackOptionsFailed,
              onRetry: () => ref.invalidate(feedbackOptionsProvider),
            ),
          ),
          _ => const Center(child: CircularProgressIndicator()),
        },
      ),
    );
  }

  Widget _form(BuildContext context, AppLocalizations l10n, FeedbackOptions o) {
    final theme = Theme.of(context);
    final online = ref.watch(customerOnlineProvider);
    final enabled = !_busy;
    final ratings = [l10n.rating1, l10n.rating2, l10n.rating3, l10n.rating4, l10n.rating5];
    String? required(String? v) => v == null ? l10n.feedbackChoose : null;
    return Form(
      key: _formKey,
      child: ListView(
        key: const Key('feedback.body'),
        padding: const EdgeInsets.all(AppSpacing.lg).withSafeBottom(context),
        children: [
          const CustomerOfflineBanner(),
          if (_error != null) ...[
            StatusBanner(
              key: const Key('feedback.error'),
              tone: BannerTone.danger,
              icon: LucideIcons.circleAlert,
              title: _error!,
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          Text(l10n.feedbackRatingLabel, style: theme.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (var i = 1; i <= 5; i++)
                ChoiceChip(
                  key: Key('feedback.rating.$i'),
                  avatar: Icon(LucideIcons.star, size: 16, color: (_rating ?? 0) >= i ? Colors.amber.shade700 : null),
                  label: Text('$i · ${ratings[i - 1]}'),
                  selected: _rating == i,
                  onSelected: enabled
                      ? (_) => setState(() {
                          _rating = i;
                          _ratingMissing = false;
                        })
                      : null,
                ),
            ],
          ),
          if (_ratingMissing)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xs),
              child: Text(
                l10n.feedbackRatingRequired,
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error),
              ),
            ),
          const SizedBox(height: AppSpacing.lg),
          DropdownButtonFormField<String>(
            key: const Key('feedback.branch'),
            initialValue: _branch,
            isExpanded: true,
            decoration: InputDecoration(labelText: l10n.feedbackBranch),
            hint: Text(l10n.feedbackChoose),
            items: [for (final b in o.branches) DropdownMenuItem(value: b.value, child: Text(b.label))],
            onChanged: enabled ? (v) => setState(() => _branch = v) : null,
            validator: required,
          ),
          const SizedBox(height: AppSpacing.md),
          DropdownButtonFormField<String>(
            key: const Key('feedback.classification'),
            initialValue: _classification,
            isExpanded: true,
            decoration: InputDecoration(labelText: l10n.feedbackClassification),
            hint: Text(l10n.feedbackChoose),
            items: [for (final c in o.classifications) DropdownMenuItem(value: c.value, child: Text(c.label))],
            onChanged: enabled ? (v) => setState(() => _classification = v) : null,
            validator: required,
          ),
          const SizedBox(height: AppSpacing.md),
          TextFormField(
            key: const Key('feedback.phone'),
            controller: _phone,
            enabled: enabled,
            keyboardType: TextInputType.phone,
            inputFormatters: [LengthLimitingTextInputFormatter(30)],
            decoration: InputDecoration(labelText: l10n.feedbackPhone),
            validator: (v) => kPhonePattern.hasMatch(v?.trim() ?? '') ? null : l10n.raisePhoneInvalid,
          ),
          const SizedBox(height: AppSpacing.md),
          SwitchListTile(
            key: const Key('feedback.compliment'),
            contentPadding: EdgeInsets.zero,
            value: _hasCompliment,
            onChanged: enabled ? (v) => setState(() => _hasCompliment = v) : null,
            title: Text(l10n.feedbackCompliment),
          ),
          if (_hasCompliment)
            TextField(
              controller: _compliment,
              enabled: enabled,
              minLines: 2,
              maxLines: 5,
              maxLength: 2000,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(hintText: l10n.feedbackComplimentHint),
            ),
          SwitchListTile(
            key: const Key('feedback.complaint'),
            contentPadding: EdgeInsets.zero,
            value: _hasComplaint,
            onChanged: enabled ? (v) => setState(() => _hasComplaint = v) : null,
            title: Text(l10n.feedbackComplaint),
          ),
          if (_hasComplaint)
            TextField(
              controller: _complaint,
              enabled: enabled,
              minLines: 2,
              maxLines: 5,
              maxLength: 2000,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(hintText: l10n.feedbackComplaintHint),
            ),
          const SizedBox(height: AppSpacing.xl),
          PrimaryButton(
            key: const Key('feedback.submit'),
            label: l10n.feedbackSubmit,
            busyLabel: l10n.requestSending,
            icon: LucideIcons.send,
            busy: _busy,
            onPressed: online ? () => unawaited(_send(l10n)) : null,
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
