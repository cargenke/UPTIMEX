import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:uptimex/core/theme/app_images.dart';
import 'package:uptimex/core/theme/app_tokens.dart';
import 'package:uptimex/core/theme/theme_extensions.dart';
import 'package:uptimex/core/utils/clock.dart';
import 'package:uptimex/core/utils/formatters.dart';
import 'package:uptimex/core/utils/launchers.dart';
import 'package:uptimex/core/widgets/error_view.dart';
import 'package:uptimex/core/widgets/photo_header.dart';
import 'package:uptimex/core/widgets/primary_button.dart';
import 'package:uptimex/core/widgets/section_card.dart';
import 'package:uptimex/core/widgets/skeleton.dart';
import 'package:uptimex/core/widgets/status_banner.dart';
import 'package:uptimex/domain/entities/job_detail.dart';
import 'package:uptimex/domain/entities/job_priority.dart';
import 'package:uptimex/domain/entities/job_status.dart';
import 'package:uptimex/domain/job_lifecycle.dart';
import 'package:uptimex/features/technician/job_details/application/job_action_controller.dart';
import 'package:uptimex/features/technician/job_details/presentation/lifecycle_flow.dart';
import 'package:uptimex/features/technician/job_details/presentation/status_stepper.dart';
import 'package:uptimex/features/technician/job_details/presentation/work_timer.dart';
import 'package:uptimex/features/technician/jobs/application/jobs_providers.dart';
import 'package:uptimex/features/technician/jobs/presentation/job_format.dart';
import 'package:uptimex/features/technician/jobs/presentation/widgets/job_chips.dart';
import 'package:uptimex/features/technician/jobs/presentation/widgets/quick_actions.dart';
import 'package:uptimex/features/technician/parts/presentation/parts_section.dart';
import 'package:uptimex/features/technician/photos/presentation/photos_section.dart';
import 'package:uptimex/features/technician/signature/presentation/signature_section.dart';
import 'package:uptimex/features/technician/sync/presentation/sync_banner.dart';
import 'package:uptimex/l10n/app_localizations.dart';

/// Job detail: stepper and chips at the top, then sections, then a sticky
/// bottom bar with the lifecycle actions the server allows (`detail.actions`),
/// above Call and Navigate.
class JobDetailScreen extends ConsumerWidget {
  const JobDetailScreen({required this.jobId, this.onClose, super.key});

  final String jobId;

  /// Set when shown in the wide-screen detail pane: a close button instead of Back.
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final provider = jobDetailProvider(jobId);
    final async = ref.watch(provider);
    final detail = async.value;
    Future<void> refresh() => ref.read(jobDetailBaseProvider(jobId).notifier).refresh();
    void act(JobAction action) {
      if (detail == null) return;
      unawaited(performJobAction(context, ref, job: detail.job, action: action));
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(detail?.job.number ?? ''),
        backgroundColor: Colors.transparent,
        shape: const Border(),
        flexibleSpace: const AppBarPhoto(AppImages.historyHeader),
        automaticallyImplyLeading: onClose == null,
        actions: [
          if (onClose != null)
            IconButton(
              key: const Key('detail.closePane'),
              tooltip: l10n.closePane,
              icon: const Icon(LucideIcons.x),
              onPressed: onClose,
            ),
        ],
      ),
      body: PageBackground(
        child: RefreshIndicator(
          onRefresh: refresh,
          child: async.when(
            skipLoadingOnRefresh: true,
            loading: () => ListView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              children: const [
                SkeletonJobCard(tall: true),
                SizedBox(height: AppSpacing.md),
                SkeletonJobCard(),
                SizedBox(height: AppSpacing.md),
                SkeletonJobCard(),
              ],
            ),
            error: (e, _) => ListView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              children: [ErrorView(error: e, onRetry: refresh)],
            ),
            data: (d) => _DetailBody(
              detail: d,
              now: ref.watch(clockProvider)(),
              onAction: act,
            ),
          ),
        ),
      ),
      bottomNavigationBar: detail == null
          ? null
          : _BottomBar(
              detail: detail,
              l10n: l10n,
              sending: ref.watch(jobActionProvider(jobId)),
              onAction: act,
            ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.detail,
    required this.l10n,
    required this.sending,
    required this.onAction,
  });

  final JobDetail detail;
  final AppLocalizations l10n;

  /// The action being sent, if any. Every action button is disabled meanwhile.
  final JobAction? sending;
  final void Function(JobAction) onAction;

  @override
  Widget build(BuildContext context) {
    final mapsUri = buildMapsUri(
      mapsUrl: detail.site.mapsUrl,
      latitude: detail.site.latitude,
      longitude: detail.site.longitude,
      query: detail.site.searchQuery,
    );
    final phone = buildTelUri(detail.customer.phone);
    final actions = _actionRow();
    final hasQuick = mapsUri != null || phone != null;
    if (actions == null && !hasQuick) return const SizedBox.shrink();
    return Material(
      color: Theme.of(context).colorScheme.surface,
      child: SafeArea(
        top: false,
        child: Container(
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: context.brandColors.border)),
          ),
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.lg,
            AppSpacing.md,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ?actions,
              if (actions != null && hasQuick) const SizedBox(height: AppSpacing.sm),
              if (hasQuick)
                Row(
                  children: [
                    if (phone != null)
                      Expanded(
                        child: CallButton(
                          phone: detail.customer.phone,
                          expanded: true,
                        ),
                      ),
                    if (phone != null && mapsUri != null) const SizedBox(width: AppSpacing.sm),
                    if (mapsUri != null)
                      Expanded(
                        child: NavigateButton(uri: mapsUri, expanded: true),
                      ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// Only the actions the server allows now. In progress: Pause beside Complete.
  Widget? _actionRow() {
    if (detail.job.status.isReadOnly) return null;
    final a = detail.actions;
    final idle = sending == null;
    VoidCallback? tap(JobAction action) => idle ? () => onAction(action) : null;

    PrimaryButton primary(JobAction action, String label, String busyLabel) => PrimaryButton(
      key: Key('detail.action.${action.name}'),
      label: label,
      busyLabel: busyLabel,
      icon: LucideIcons.play,
      busy: sending == action,
      onPressed: tap(action),
    );

    if (a.canStart) return primary(JobAction.start, l10n.startJob, l10n.startingJob);
    if (a.canResume) return primary(JobAction.resume, l10n.resumeJob, l10n.resumingJob);

    final pausing = sending == JobAction.pause;
    final pause = a.canPause
        ? OutlinedButton.icon(
            key: const Key('detail.action.pause'),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(AppSizes.primaryButtonHeight),
            ),
            onPressed: tap(JobAction.pause),
            icon: pausing
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2.4),
                  )
                : const Icon(LucideIcons.pause, size: 20),
            label: Text(pausing ? l10n.pausingJob : l10n.pauseJob),
          )
        : null;
    final complete = a.canComplete
        ? PrimaryButton(
            key: const Key('detail.action.complete'),
            label: l10n.completeJob,
            icon: LucideIcons.circleCheck,
            onPressed: tap(JobAction.complete),
          )
        : null;
    if (pause != null && complete != null) {
      return Row(
        children: [
          Expanded(child: pause),
          const SizedBox(width: AppSpacing.sm),
          Expanded(flex: 2, child: complete),
        ],
      );
    }
    return pause ?? complete;
  }
}

class _DetailBody extends StatelessWidget {
  const _DetailBody({
    required this.detail,
    required this.now,
    required this.onAction,
  });

  final JobDetail detail;
  final DateTime now;
  final void Function(JobAction) onAction;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final job = detail.job;
    const gap = SizedBox(height: AppSpacing.md);
    final clock = WorkClock.from(detail);
    final subJobName = detail.subJobOptions.where((o) => o.id == detail.report.subJobId).firstOrNull?.name;

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.xl,
      ),
      children: [
        const SyncBanner(),
        // Header: who, what, and where in the lifecycle.
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.xs,
                  children: [
                    StatusChip(
                      status: job.status,
                      serverLabel: job.statusLabel,
                    ),
                    if (job.priority != JobPriority.normal) PriorityChip(priority: job.priority),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  detail.customer.name ?? job.customerName ?? '',
                  style: theme.textTheme.titleLarge,
                ),
                Text(
                  [
                    detail.jobTypeName,
                    job.equipment,
                  ].whereType<String>().join(' · '),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: context.brandColors.mutedText,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                StatusStepper(status: job.status),
                if (job.status.isActive && clock.hasAny) ...[
                  const SizedBox(height: AppSpacing.lg),
                  WorkTimer(clock: clock),
                ],
              ],
            ),
          ),
        ),
        ..._banners(context, l10n, clock),
        ..._billing(context, l10n),
        ..._missingToComplete(l10n),
        if (detail.problemText case final p?) ...[
          gap,
          SectionCard(
            title: l10n.sectionProblem,
            icon: LucideIcons.fileText,
            children: [SelectableText(p, style: theme.textTheme.bodyMedium)],
          ),
        ],
        gap,
        SectionCard(
          title: l10n.sectionCustomerSite,
          icon: LucideIcons.building2,
          children: [
            InfoRow(label: l10n.fieldCustomer, value: detail.customer.name),
            InfoRow(label: l10n.fieldCompany, value: detail.customer.company),
            InfoRow(label: l10n.fieldContact, value: detail.customer.contact),
            InfoRow(label: l10n.fieldPhone, value: detail.customer.phone),
            InfoRow(label: l10n.fieldSite, value: detail.site.name),
            InfoRow(label: l10n.fieldAddress, value: detail.site.address),
            InfoRow(label: l10n.fieldTown, value: detail.site.town),
            InfoRow(label: l10n.fieldSiteNotes, value: detail.site.notes),
          ],
        ),
        gap,
        SectionCard(
          title: l10n.sectionSchedule,
          icon: LucideIcons.calendarClock,
          children: [
            InfoRow(
              label: l10n.fieldScheduled,
              value: scheduleLabel(l10n, job, now),
            ),
            InfoRow(
              label: l10n.fieldRequested,
              value: detail.requestedDate == null ? null : AppFormat.shortDate(detail.requestedDate!),
            ),
            InfoRow(
              label: l10n.fieldExpectedDuration,
              value: detail.expectedDurationMinutes == null
                  ? null
                  : formatMinutes(l10n, detail.expectedDurationMinutes!),
            ),
            InfoRow(label: l10n.fieldType, value: detail.jobTypeName),
          ],
        ),
        if (detail.equipment case final e?) ...[
          gap,
          SectionCard(
            title: l10n.sectionEquipment,
            icon: LucideIcons.cog,
            children: [
              InfoRow(label: l10n.fieldEquipment, value: e.name),
              InfoRow(label: l10n.fieldModel, value: e.model),
              InfoRow(label: l10n.fieldManufacturer, value: e.manufacturer),
              InfoRow(label: l10n.fieldSerial, value: e.serialNumber),
              InfoRow(label: l10n.fieldProductLine, value: e.productLine),
            ],
          ),
        ],
        if (detail.report.hasNotes || detail.report.workLocation != null || subJobName != null) ...[
          gap,
          SectionCard(
            title: l10n.sectionNotes,
            icon: LucideIcons.stickyNote,
            children: [
              InfoRow(label: l10n.subJobLabel, value: subJobName),
              InfoRow(label: l10n.workLocationLabel, value: detail.report.workLocation),
              InfoRow(
                label: l10n.fieldTechnicianNotes,
                value: detail.report.technicianNotes,
              ),
              InfoRow(label: l10n.reviewRecommendation, value: detail.report.technicianRecommendation),
              InfoRow(
                label: l10n.fieldCustomerComments,
                value: detail.report.customerComments,
              ),
            ],
          ),
        ],
        gap,
        PartsSection(detail: detail),
        gap,
        PhotosSection(detail: detail),
        SignatureSection(detail: detail),
        gap,
        _TimeSection(detail: detail),
        if (detail.timeline.isNotEmpty) ...[
          gap,
          SectionCard(
            title: l10n.sectionActivity,
            icon: LucideIcons.history,
            children: [
              for (final t in detail.timeline.reversed)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.md),
                  child: MergeSemantics(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          t.label ?? t.status ?? '',
                          style: theme.textTheme.titleSmall,
                        ),
                        Text(
                          [
                            if (t.at != null) formatDateTime(t.at!),
                            if (t.by case final b? when b.isNotEmpty) l10n.byPerson(b),
                          ].join(' · '),
                          style: theme.textTheme.bodySmall,
                        ),
                        if (t.note case final n? when n.isNotEmpty) Text(n, style: theme.textTheme.bodyMedium),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }

  List<Widget> _banners(
    BuildContext context,
    AppLocalizations l10n,
    WorkClock clock,
  ) {
    const gap = SizedBox(height: AppSpacing.md);
    return switch (detail.job.status) {
      JobStatus.cancelled => [
        gap,
        StatusBanner(
          tone: BannerTone.danger,
          icon: LucideIcons.circleX,
          title: l10n.statusCancelled,
          detail: l10n.readOnlyCancelled,
        ),
      ],
      // Invoiced and paid are later office steps; to the technician they're done too.
      JobStatus.completed || JobStatus.invoiced || JobStatus.paid => [
        gap,
        StatusBanner(
          tone: BannerTone.success,
          icon: LucideIcons.circleCheck,
          title: detail.job.statusLabel ?? detail.job.status.label(l10n),
          detail: l10n.readOnlyCompleted,
        ),
      ],
      // Banner 7 (paused): the reason, the stopped timer and Resume.
      JobStatus.paused => [
        gap,
        StatusBanner(
          key: const Key('detail.pausedBanner'),
          tone: BannerTone.warning,
          icon: LucideIcons.pause,
          title: detail.pauseReason == null ? l10n.pausedNoReason : l10n.pausedBannerTitle(detail.pauseReason!),
          detail: clock.workedClosed > Duration.zero
              ? l10n.timerStoppedAt(formatClock(clock.workedClosed))
              : (detail.pausedAt == null ? null : l10n.pausedSince(formatDateTime(detail.pausedAt!))),
          actionLabel: detail.actions.canResume ? l10n.resumeJob : null,
          onAction: detail.actions.canResume ? () => onAction(JobAction.resume) : null,
        ),
      ],
      _ => const [],
    };
  }

  /// AMC-covered or paid job, as the web job page shows it.
  List<Widget> _billing(BuildContext context, AppLocalizations l10n) {
    final b = detail.billing;
    if (b == null) return const [];
    const gap = SizedBox(height: AppSpacing.md);
    final c = b.contract;
    if (b.unitOnAmc || b.basis == BillingBasis.amc) {
      final until = c?.endDate == null ? null : AppFormat.shortDate(c!.endDate!);
      return [
        gap,
        StatusBanner(
          key: const Key('detail.billing.amc'),
          tone: BannerTone.info,
          icon: LucideIcons.shieldCheck,
          title: l10n.billingAmcTitle,
          detail: b.label ?? (c?.number != null && until != null ? l10n.billingContractUntil(c!.number!, until) : null),
          actionLabel: c == null ? null : l10n.billingCoverageAction,
          onAction: c == null ? null : () => _showCoverage(context, l10n, c),
        ),
      ];
    }
    if (b.basis == BillingBasis.paid) {
      return [
        gap,
        StatusBanner(
          key: const Key('detail.billing.paid'),
          tone: BannerTone.neutral,
          icon: LucideIcons.receipt,
          title: l10n.billingPaidTitle,
          detail: b.label,
        ),
      ];
    }
    return const [];
  }

  /// `actions.missing_to_complete`: what the server still needs before Complete.
  List<Widget> _missingToComplete(AppLocalizations l10n) {
    final missing = detail.actions.missingToComplete;
    if (missing.isEmpty || !detail.job.status.isActive) return const [];
    return [
      const SizedBox(height: AppSpacing.md),
      StatusBanner(
        key: const Key('detail.missingToComplete'),
        tone: BannerTone.warning,
        icon: LucideIcons.listChecks,
        title: l10n.missingToCompleteTitle,
        detail: missing.values.join('\n'),
      ),
    ];
  }

  static Future<void> _showCoverage(BuildContext context, AppLocalizations l10n, AmcContract c) =>
      showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        isScrollControlled: true,
        useSafeArea: true,
        builder: (sheet) {
          final theme = Theme.of(sheet);
          return SafeArea(
            child: ListView(
              key: const Key('detail.billing.coverage'),
              shrinkWrap: true,
              padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.xl),
              children: [
                Text(l10n.billingCoverageTitle, style: theme.textTheme.titleLarge),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  [
                    ?c.number,
                    ?c.name,
                    if (c.endDate != null) AppFormat.shortDate(c.endDate!),
                  ].join(' · '),
                  style: theme.textTheme.bodyMedium?.copyWith(color: sheet.brandColors.mutedText),
                ),
                const SizedBox(height: AppSpacing.lg),
                if (c.coverage.isEmpty)
                  Text(l10n.billingCoverageEmpty, style: theme.textTheme.bodyMedium)
                else
                  for (final line in c.coverage)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(LucideIcons.check, size: 18, color: sheet.statusColors.success.foreground),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(child: Text(line, style: theme.textTheme.bodyMedium)),
                        ],
                      ),
                    ),
              ],
            ),
          );
        },
      );
}

class _TimeSection extends StatelessWidget {
  const _TimeSection({required this.detail});

  final JobDetail detail;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    String? at(DateTime? d) => d == null ? null : formatDateTime(d);
    String? mins(int? m) => m == null ? null : formatMinutes(l10n, m);
    final r = detail.report;
    final hasAny =
        r.hasTime ||
        [
          detail.dispatchedAt,
          detail.arrivedAt,
          detail.startedAt,
          detail.pausedAt,
          detail.completedAt,
        ].any((d) => d != null);

    return SectionCard(
      title: l10n.sectionTime,
      icon: LucideIcons.timer,
      children: hasAny
          ? [
              InfoRow(
                label: l10n.fieldDispatched,
                value: at(detail.dispatchedAt),
              ),
              InfoRow(label: l10n.fieldArrived, value: at(detail.arrivedAt)),
              InfoRow(label: l10n.fieldStarted, value: at(detail.startedAt)),
              InfoRow(label: l10n.fieldPaused, value: at(detail.pausedAt)),
              InfoRow(
                label: l10n.fieldCompleted,
                value: at(detail.completedAt),
              ),
              InfoRow(label: l10n.fieldTravel, value: mins(r.travelMinutes)),
              InfoRow(label: l10n.fieldWork, value: mins(r.workMinutes)),
              InfoRow(label: l10n.fieldBreak, value: mins(r.breakMinutes)),
            ]
          : [
              Text(
                l10n.timeNone,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
    );
  }
}
