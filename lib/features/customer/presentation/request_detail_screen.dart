import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:open_filex/open_filex.dart';
import 'package:uptimex/core/errors/failure.dart';
import 'package:uptimex/core/errors/failure_messages.dart';
import 'package:uptimex/core/errors/result.dart';
import 'package:uptimex/core/theme/app_tokens.dart';
import 'package:uptimex/core/theme/theme_extensions.dart';
import 'package:uptimex/core/widgets/error_view.dart';
import 'package:uptimex/core/widgets/section_card.dart';
import 'package:uptimex/core/widgets/skeleton.dart';
import 'package:uptimex/core/widgets/status_banner.dart';
import 'package:uptimex/features/customer/application/customer_providers.dart';
import 'package:uptimex/features/customer/data/customer_api.dart';
import 'package:uptimex/features/customer/data/customer_files.dart';
import 'package:uptimex/features/customer/domain/customer_models.dart';
import 'package:uptimex/features/customer/presentation/attachments.dart';
import 'package:uptimex/features/customer/presentation/customer_widgets.dart';
import 'package:uptimex/features/customer/presentation/request_actions.dart';
import 'package:uptimex/l10n/app_localizations.dart';
import 'package:uptimex/router.dart';

/// Opens a downloaded file with the phone's viewer; false when nothing can open it.
typedef FileOpener = Future<bool> Function(String name, List<int> bytes);

Future<bool> _openWithPhone(String name, List<int> bytes) async {
  final dir = await customerFilesDir();
  await dir.create(recursive: true);
  // Only the base name: a server name can't write outside the folder.
  final safe = name.split(RegExp(r'[\\/]')).last.replaceAll(RegExp(r'[^\w.\- ]'), '_');
  final file = File('${dir.path}${Platform.pathSeparator}${safe.isEmpty ? 'file' : safe}');
  await file.writeAsBytes(bytes, flush: true);
  final r = await OpenFilex.open(file.path);
  return r.type == ResultType.done;
}

final fileOpenerProvider = Provider<FileOpener>((ref) => _openWithPhone);

/// One request (GET /requests/{id}): status, progress, details and the conversation,
/// with a reply box while the request is open.
class RequestDetailScreen extends ConsumerWidget {
  const RequestDetailScreen({required this.requestId, super.key});

  final String requestId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final async = ref.watch(requestDetailProvider(requestId));
    final d = async.value;
    return Scaffold(
      appBar: AppBar(title: Text(d?.summary.number ?? l10n.navRequests)),
      body: d == null
          ? Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: async.hasError
                  ? ErrorView(error: async.error!, onRetry: () => ref.invalidate(requestDetailProvider(requestId)))
                  : const SkeletonJobCard(tall: true),
            )
          : Column(
              children: [
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: () => ref.read(requestDetailProvider(requestId).notifier).refresh(),
                    child: ListView(
                      key: const Key('request.body'),
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      children: [const CustomerOfflineBanner(), ..._content(context, l10n, d)],
                    ),
                  ),
                ),
                if (d.actions.canReply)
                  _ReplyBox(key: ValueKey('reply.$requestId'), requestId: requestId, limits: d.filesAllowed)
                else
                  _ClosedNote(text: l10n.requestReplyClosed),
              ],
            ),
    );
  }

  List<Widget> _content(BuildContext context, AppLocalizations l10n, RequestDetail d) {
    const gap = SizedBox(height: AppSpacing.lg);
    final theme = Theme.of(context);
    final s = d.summary;
    final waiting = [
      if (d.actions.canConfirmOrder)
        (
          const Key('request.confirmOrder'),
          l10n.requestQuoteWaiting,
          LucideIcons.fileCheck,
          l10n.quoteConfirmAction,
          () => showDocumentActionSheet(context, d, DocumentAction.confirmOrder),
        ),
      if (d.actions.canAcceptProposal)
        (
          const Key('request.acceptProposal'),
          l10n.requestProposalWaiting,
          LucideIcons.fileSignature,
          l10n.proposalAcceptAction,
          () => showDocumentActionSheet(context, d, DocumentAction.acceptProposal),
        ),
      if (d.actions.feedbackDue && !d.actions.feedbackGiven)
        (
          const Key('request.feedback'),
          l10n.requestFeedbackWaiting,
          LucideIcons.star,
          l10n.feedbackAction,
          () => context.push(AppRoutes.customerFeedback(s.id)),
        ),
    ];
    // Service, repair and breakdown requests have a technician visit; parts, units
    // and AMC requests don't.
    final isVisit = !s.isParts && !s.isAmc;
    final closedEarly = (isVisit && d.isStopped) || (s.isParts && d.partsCancelled) || (s.isAmc && d.amcStopped);
    final notices = [
      if (isVisit && d.isStopped) ('stopped', BannerTone.neutral, LucideIcons.circleX, l10n.requestStoppedNotice),
      if (s.isParts && d.partsCancelled)
        (
          'cancelled',
          BannerTone.neutral,
          LucideIcons.circleX,
          d.isUnits ? l10n.requestUnitsCancelled : l10n.requestPartsCancelled,
        )
      else if (s.isParts && d.partsBackOrder)
        (
          'backOrder',
          BannerTone.warning,
          LucideIcons.clock,
          d.isUnits ? l10n.requestUnitsBackOrder : l10n.requestPartsBackOrder,
        ),
      if (s.isAmc && d.amcStopped)
        (
          'amcStopped',
          BannerTone.neutral,
          LucideIcons.circleX,
          l10n.requestAmcStopped((d.amcStageLabel ?? s.status ?? '').toLowerCase()),
        ),
      if (s.isAmc && d.amcStage == 'accepted')
        ('amcAccepted', BannerTone.success, LucideIcons.circleCheck, l10n.requestAmcAccepted),
    ];
    return [
      Text([s.type, s.unit].whereType<String>().join(' · '), style: theme.textTheme.titleMedium),
      const SizedBox(height: AppSpacing.sm),
      Wrap(
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.xs,
        children: [
          if (s.status case final st?) ToneChip(key: const Key('request.status'), tone: s.tone, label: st),
          if (s.isBreakdown) ToneChip(tone: RequestTone.held, label: l10n.requestUrgent),
        ],
      ),
      for (final (key, title, icon, action, onAction) in waiting) ...[
        const SizedBox(height: AppSpacing.md),
        StatusBanner(
          key: key,
          tone: BannerTone.info,
          icon: icon,
          title: title,
          actionLabel: action,
          onAction: () => unawaited(onAction()),
        ),
      ],
      for (final (key, tone, icon, text) in notices) ...[
        const SizedBox(height: AppSpacing.md),
        StatusBanner(key: Key('request.notice.$key'), tone: tone, icon: icon, title: text),
      ],
      if (d.steps.isNotEmpty && !closedEarly) ...[
        gap,
        SectionCard(
          title: d.partsStageLabel ?? l10n.requestProgressTitle,
          icon: LucideIcons.listChecks,
          children: [StepList(steps: d.steps)],
        ),
      ],
      gap,
      SectionCard(
        title: l10n.requestDetailsTitle,
        icon: LucideIcons.fileText,
        children: [
          InfoRow(
            label: l10n.requestRaised,
            value: switch ((s.raisedOn, s.raisedBy)) {
              (final on?, final by?) => l10n.requestRaisedByOn(on, by),
              (final on?, null) => on,
              _ => null,
            },
          ),
          InfoRow(label: l10n.requestYourRequest, value: d.description),
          InfoRow(label: l10n.requestBilling, value: d.billingText),
          InfoRow(label: l10n.requestPreferredDate, value: d.preferredDate),
          InfoRow(label: l10n.requestVisitTime, value: [s.visit, d.visitTime].whereType<String>().join(' ')),
          InfoRow(
            label: l10n.requestTechnician,
            value: s.technician ?? (isVisit && !d.isStopped && d.completedAt == null ? l10n.requestNotAssigned : null),
          ),
          InfoRow(label: l10n.requestArrived, value: d.arrivedAt),
          InfoRow(label: s.isParts ? l10n.requestSupplied : l10n.requestCompleted, value: d.completedAt),
          InfoRow(label: l10n.requestYourComments, value: d.customerComments),
          InfoRow(label: l10n.fieldSite, value: d.site),
          InfoRow(label: l10n.requestTeam, value: d.team),
          InfoRow(label: l10n.amcSalesperson, value: d.amcSalesperson),
          InfoRow(
            label: l10n.amcPackageLabel,
            value: d.amcPackage == null
                ? null
                : [d.amcPackage!.name, d.amcPackage!.price].whereType<String>().join(' · '),
          ),
        ],
      ),
      if (d.amcContract case final c?) ...[
        gap,
        SectionCard(
          key: const Key('request.contract'),
          title: l10n.amcContractTitle,
          icon: LucideIcons.shieldCheck,
          children: [
            InfoRow(label: l10n.amcTitle, value: [c.number, c.name].whereType<String>().join(' · ')),
            if (c.from != null && c.to != null)
              InfoRow(label: l10n.amcPeriodLabel, value: l10n.amcContractPeriod(c.from!, c.to!)),
            for (final line in c.coverage)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                child: Text('• $line', style: theme.textTheme.bodyMedium),
              ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              l10n.requestContractHint,
              style: theme.textTheme.bodySmall?.copyWith(color: context.brandColors.mutedText),
            ),
          ],
        ),
      ],
      gap,
      Text(l10n.requestConversationTitle, style: theme.textTheme.titleMedium),
      const SizedBox(height: AppSpacing.sm),
      if (d.thread.isEmpty)
        Text(l10n.requestNoMessages, style: theme.textTheme.bodyMedium?.copyWith(color: context.brandColors.mutedText))
      else
        ..._thread(d.thread),
      if (d.unitId case final unit? when unit.isNotEmpty) ...[
        const SizedBox(height: AppSpacing.md),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            key: const Key('request.unitHistory'),
            onPressed: () => context.push(AppRoutes.customerUnit(unit)),
            icon: const Icon(LucideIcons.history, size: 18),
            label: Text(l10n.requestUnitHistory),
          ),
        ),
      ],
    ];
  }
}

/// Splits the server's "20 Nov 2026, 10:02" into its day and time parts.
(String?, String?) _dayAndTime(String? at) {
  if (at == null) return (null, null);
  final i = at.lastIndexOf(', ');
  return i < 0 ? (null, at) : (at.substring(0, i), at.substring(i + 2));
}

/// Same sender and same day: the bubbles group together.
bool _sameRun(ThreadMessage a, ThreadMessage b) =>
    a.mine == b.mine && a.who == b.who && _dayAndTime(a.at).$1 == _dayAndTime(b.at).$1;

/// The conversation as chat: a day line when the day changes, and runs of
/// messages from one sender grouped under one name.
List<Widget> _thread(List<ThreadMessage> thread) => [
  for (var i = 0; i < thread.length; i++) ...[
    if (_dayAndTime(thread[i].at).$1 case final day? when i == 0 || _dayAndTime(thread[i - 1].at).$1 != day)
      _DaySeparator(day: day),
    _MessageBubble(
      message: thread[i],
      first: i == 0 || !_sameRun(thread[i - 1], thread[i]),
      last: i == thread.length - 1 || !_sameRun(thread[i], thread[i + 1]),
    ),
  ],
];

class _DaySeparator extends StatelessWidget {
  const _DaySeparator({required this.day});

  final String day;

  String _label(AppLocalizations l10n) {
    final date = DateFormat('d MMM yyyy', 'en').tryParse(day);
    if (date == null) return day;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final diff = today.difference(DateTime(date.year, date.month, date.day)).inDays;
    return switch (diff) {
      0 => l10n.chatToday,
      1 => l10n.chatYesterday,
      _ => day,
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.brandColors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: Row(
        children: [
          Expanded(child: Divider(color: colors.border)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: Text(
              _label(AppLocalizations.of(context)),
              style: theme.textTheme.labelSmall?.copyWith(color: colors.mutedText),
            ),
          ),
          Expanded(child: Divider(color: colors.border)),
        ],
      ),
    );
  }
}

class _MessageBubble extends ConsumerWidget {
  const _MessageBubble({required this.message, this.first = true, this.last = true});

  final ThreadMessage message;

  /// First / last message of a run from the same sender.
  final bool first;
  final bool last;

  static const _avatar = 28.0;

  Future<void> _open(BuildContext context, WidgetRef ref, ThreadFile f) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final url = f.url;
    if (url == null) return;
    messenger.showSnackBar(SnackBar(content: Text(l10n.fileDownloading(f.name))));
    final r = await ref.read(customerApiProvider).download(url);
    final opened = switch (r) {
      Ok(:final value) => await ref.read(fileOpenerProvider)(f.name, value),
      Err() => false,
    };
    messenger.hideCurrentSnackBar();
    if (!opened) {
      final failure = r.failureOrNull;
      messenger.showSnackBar(
        SnackBar(
          content: Text(failure == null ? l10n.fileOpenFailed : (failure.serverMessage ?? failure.message(l10n))),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final mine = message.mine;
    final colors = context.brandColors;
    final bubble = mine ? scheme.primary : scheme.surface;
    final onBubble = mine ? scheme.onPrimary : scheme.onSurface;
    final muted = mine ? scheme.onPrimary.withValues(alpha: 0.75) : colors.mutedText;
    // "You" on your own bubble says nothing; a colleague's name on the account does.
    final who = message.who;
    final showName = first && who != null && !(mine && who.toLowerCase() == 'you');
    // The stage rides with the time ("Quotation shared · 08:00"), small and out of the way.
    final footer = [message.stage, _dayAndTime(message.at).$2].whereType<String>().join(' · ');

    // Tight corner on the sender's side, at the end of a run (WhatsApp/Telegram style).
    const big = Radius.circular(18);
    const small = Radius.circular(4);
    final radius = BorderRadius.only(
      topLeft: !mine && !first ? small : big,
      topRight: mine && !first ? small : big,
      bottomLeft: !mine ? small : big,
      bottomRight: mine ? small : big,
    );

    final bubbleBox = Container(
      padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.sm, AppSpacing.md, AppSpacing.xs + 2),
      decoration: BoxDecoration(
        color: bubble,
        borderRadius: radius,
        border: mine ? null : Border.all(color: colors.border),
      ),
      child: IntrinsicWidth(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (message.body.isNotEmpty)
              SelectableText(message.body, style: theme.textTheme.bodyMedium?.copyWith(color: onBubble, height: 1.35)),
            for (final f in message.files)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.xs),
                child: _FileCard(
                  file: f,
                  mine: mine,
                  onTap: f.url == null ? null : () => unawaited(_open(context, ref, f)),
                ),
              ),
            if (footer.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(
                  footer,
                  textAlign: TextAlign.end,
                  style: theme.textTheme.labelSmall?.copyWith(color: muted),
                ),
              ),
          ],
        ),
      ),
    );

    final maxWidth = MediaQuery.sizeOf(context).width * 0.78;
    return Padding(
      padding: EdgeInsets.only(top: first ? AppSpacing.sm : 2),
      child: Column(
        crossAxisAlignment: mine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          if (showName)
            Padding(
              padding: EdgeInsets.only(
                left: mine ? 0 : _avatar + AppSpacing.sm + AppSpacing.xs,
                right: mine ? AppSpacing.xs : 0,
                bottom: AppSpacing.xs,
              ),
              child: Text(who, style: theme.textTheme.labelSmall?.copyWith(color: colors.mutedText)),
            ),
          Row(
            mainAxisAlignment: mine ? MainAxisAlignment.end : MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (!mine) ...[
                // The avatar sits beside the last bubble of a run; a gap keeps the others aligned.
                if (last) _Initials(name: who) else const SizedBox(width: _avatar),
                const SizedBox(width: AppSpacing.sm),
              ],
              Flexible(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxWidth),
                  child: bubbleBox,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Initials extends StatelessWidget {
  const _Initials({required this.name});

  final String? name;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    // "Mary, Car & General" → "M".
    final person = (name ?? '').split(',').first.trim();
    final letter = person.isEmpty ? '?' : person.characters.first.toUpperCase();
    return CircleAvatar(
      radius: _MessageBubble._avatar / 2,
      backgroundColor: scheme.secondaryContainer,
      child: Text(
        letter,
        style: Theme.of(
          context,
        ).textTheme.labelMedium?.copyWith(color: scheme.onSecondaryContainer, fontWeight: FontWeight.w600),
      ),
    );
  }
}

/// An attachment inside a bubble: type badge, the full name and its size.
class _FileCard extends StatelessWidget {
  const _FileCard({required this.file, required this.mine, this.onTap});

  final ThreadFile file;
  final bool mine;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final fg = mine ? scheme.onPrimary : scheme.onSurface;
    final card = mine ? scheme.onPrimary.withValues(alpha: 0.15) : scheme.surfaceContainerHigh;
    final ext = file.ext ?? file.name.split('.').last.toUpperCase();
    return Material(
      color: card,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        key: Key('file.${file.id}'),
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSizes.minTap, minWidth: 200),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: mine ? scheme.onPrimary : scheme.primary,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    file.viewable ? LucideIcons.fileImage : LucideIcons.fileText,
                    size: 20,
                    color: mine ? scheme.primary : scheme.onPrimary,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        file.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium?.copyWith(color: fg, fontWeight: FontWeight.w600),
                      ),
                      Text(
                        [ext, file.size].whereType<String>().join(' · '),
                        style: theme.textTheme.labelSmall?.copyWith(color: fg.withValues(alpha: 0.7)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                Icon(LucideIcons.download, size: 18, color: fg.withValues(alpha: 0.7)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ClosedNote extends StatelessWidget {
  const _ClosedNote({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => Material(
    color: Theme.of(context).colorScheme.surface,
    child: SafeArea(
      top: false,
      child: Padding(
        key: const Key('request.closed'),
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Text(text, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall),
      ),
    ),
  );
}

class _ReplyBox extends ConsumerStatefulWidget {
  const _ReplyBox({required this.requestId, required this.limits, super.key});

  final String requestId;
  final FilesAllowed limits;

  @override
  ConsumerState<_ReplyBox> createState() => _ReplyBoxState();
}

class _ReplyBoxState extends ConsumerState<_ReplyBox> {
  final _text = TextEditingController();
  List<Attachment> _files = const [];
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final l10n = AppLocalizations.of(context);
    final text = _text.text.trim();
    if (text.length < 2 && _files.isEmpty) {
      setState(() => _error = l10n.requestMessageShort);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    final r = await ref.read(customerApiProvider).sendMessage(widget.requestId, body: text, attachments: _files);
    if (!mounted) return;
    switch (r) {
      case Ok(:final value):
        ref.read(requestDetailProvider(widget.requestId).notifier).show(value);
        refreshCustomerLists(ref);
        _text.clear();
        setState(() {
          _busy = false;
          _files = const [];
        });
      case Err(:final failure):
        setState(() {
          _busy = false;
          _error = switch (failure) {
            ValidationFailure(:final fieldErrors) when fieldErrors.isNotEmpty => fieldErrors.values.first.first,
            _ => failure.serverMessage ?? failure.message(l10n),
          };
        });
        // `request_closed`: the request moved on; reload it so the box goes away.
        if (failure.code == 'request_closed') {
          unawaited(ref.read(requestDetailProvider(widget.requestId).notifier).refresh());
        }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final online = ref.watch(customerOnlineProvider);
    final enabled = online && !_busy;
    return Material(
      color: theme.colorScheme.surface,
      elevation: 4,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.sm, AppSpacing.md, AppSpacing.sm),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_error != null || !online)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                  child: Text(
                    _error ?? l10n.offlineSendDisabled,
                    key: const Key('reply.error'),
                    style: theme.textTheme.bodySmall?.copyWith(color: _error == null ? null : theme.colorScheme.error),
                  ),
                ),
              AttachmentChips(files: _files, enabled: enabled, onChanged: (f) => setState(() => _files = f)),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  AttachmentsField(
                    compact: true,
                    enabled: enabled,
                    files: _files,
                    limits: widget.limits,
                    onChanged: (f) => setState(() => _files = f),
                    onError: (e) => setState(() => _error = e),
                  ),
                  Expanded(
                    child: TextField(
                      key: const Key('reply.text'),
                      controller: _text,
                      enabled: enabled,
                      minLines: 1,
                      maxLines: 5,
                      maxLength: 2000,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: InputDecoration(hintText: l10n.requestReplyHint, counterText: ''),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  IconButton.filled(
                    key: const Key('reply.send'),
                    tooltip: _busy ? l10n.requestSending : l10n.requestSend,
                    onPressed: enabled ? () => unawaited(_send()) : null,
                    icon: _busy
                        ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
                        : const Icon(LucideIcons.send, size: 20),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
