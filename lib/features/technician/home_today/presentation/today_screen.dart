import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:uptimex/core/theme/app_images.dart';
import 'package:uptimex/core/theme/app_tokens.dart';
import 'package:uptimex/core/theme/theme_extensions.dart';
import 'package:uptimex/core/utils/clock.dart';
import 'package:uptimex/core/utils/formatters.dart';
import 'package:uptimex/core/utils/insets.dart';
import 'package:uptimex/core/widgets/brand_logo.dart';
import 'package:uptimex/core/widgets/empty_state.dart';
import 'package:uptimex/core/widgets/error_view.dart';
import 'package:uptimex/core/widgets/photo_header.dart';
import 'package:uptimex/core/widgets/skeleton.dart';
import 'package:uptimex/core/widgets/status_banner.dart';
import 'package:uptimex/domain/entities/job.dart';
import 'package:uptimex/domain/entities/job_status.dart';
import 'package:uptimex/domain/job_lifecycle.dart';
import 'package:uptimex/domain/repositories/jobs_repository.dart';
import 'package:uptimex/domain/today_plan.dart';
import 'package:uptimex/features/auth/application/auth_controller.dart';
import 'package:uptimex/features/technician/app_shell.dart';
import 'package:uptimex/features/technician/job_details/application/job_action_controller.dart';
import 'package:uptimex/features/technician/job_details/presentation/lifecycle_flow.dart';
import 'package:uptimex/features/technician/jobs/application/jobs_providers.dart';
import 'package:uptimex/features/technician/jobs/presentation/widgets/job_cards.dart';
import 'package:uptimex/features/technician/sync/presentation/sync_banner.dart';
import 'package:uptimex/l10n/app_localizations.dart';
import 'package:uptimex/router.dart';

/// Today: brand header, day stats, ONE hero job with a primary action, then the
/// rest of the jobs as a route timeline.
class TodayScreen extends ConsumerWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final auth = ref.watch(authControllerProvider);
    final user = auth is Authenticated ? auth.user : null;
    final stale = auth is Authenticated && auth.profileStale;
    final now = ref.watch(clockProvider)();
    final active = ref.watch(jobsListViewProvider(JobFilter.active));
    final summary = ref.watch(summaryProvider);

    void open(Job job) => openJob(context, ref, job.id);

    return Scaffold(
      body: PageBackground(
        light: AppImages.gearTexture,
        child: Column(
          children: [
            _TodayHeader(firstName: user?.firstName ?? '', now: now),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () async {
                  await Future.wait([
                    refreshToday(ref),
                    if (stale) ref.read(authControllerProvider.notifier).refreshProfile(),
                  ]);
                },
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.lg,
                    AppSpacing.lg,
                    AppSpacing.xl,
                  ).withSafeBottom(context),
                  children: [
                    const SyncBanner(),
                    if (stale) ...[
                      StatusBanner(
                        tone: BannerTone.neutral,
                        icon: LucideIcons.info,
                        title: l10n.profileStaleTitle,
                        detail: l10n.profileStaleDetail,
                        actionLabel: l10n.retry,
                        onAction: () => ref.read(authControllerProvider.notifier).refreshProfile(),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                    ],
                    _SummaryRow(summary: summary),
                    const SizedBox(height: AppSpacing.lg),
                    ...active.when(
                      skipLoadingOnRefresh: true,
                      loading: () => const [
                        SkeletonJobCard(tall: true),
                        SizedBox(height: AppSpacing.md),
                        SkeletonJobCard(),
                      ],
                      error: (e, _) => [
                        ErrorView(error: e, onRetry: () => refreshToday(ref)),
                      ],
                      data: (state) {
                        final plan = TodayPlan.from(state.items);
                        final hero = plan.hero;
                        if (hero == null) {
                          return [
                            const SizedBox(height: AppSpacing.xl),
                            EmptyState(
                              icon: LucideIcons.clipboardList,
                              title: l10n.noActiveJobsTitle,
                              detail: l10n.noActiveJobsDetail,
                            ),
                          ];
                        }
                        return [
                          HeroJobCard(
                            job: hero,
                            now: now,
                            onOpen: () => open(hero),
                            action: _heroAction(
                              context,
                              ref,
                              l10n,
                              hero,
                              () => open(hero),
                            ),
                          ),
                          if (plan.upcoming.isNotEmpty) ...[
                            const SizedBox(height: AppSpacing.xl),
                            Semantics(
                              header: true,
                              child: Text(
                                l10n.upNext,
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            for (final (i, job) in plan.upcoming.indexed)
                              TimelineJobTile(
                                key: ValueKey('today.timeline.${job.id}'),
                                job: job,
                                now: now,
                                isLast: i == plan.upcoming.length - 1,
                                onTap: () => open(job),
                              ),
                          ],
                        ];
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The hero's one primary action, from the job's status (list items carry no
/// `actions` flags; the server still validates). Complete opens the completion wizard.
HeroAction _heroAction(
  BuildContext context,
  WidgetRef ref,
  AppLocalizations l10n,
  Job job,
  VoidCallback open,
) {
  final sending = ref.watch(jobActionProvider(job.id));
  void run(JobAction a) => unawaited(performJobAction(context, ref, job: job, action: a));
  return switch (job.status) {
    JobStatus.dispatched => (
      label: l10n.startJob,
      busyLabel: l10n.startingJob,
      icon: LucideIcons.play,
      busy: sending == JobAction.start,
      onPressed: () => run(JobAction.start),
    ),
    JobStatus.paused => (
      label: l10n.resumeJob,
      busyLabel: l10n.resumingJob,
      icon: LucideIcons.play,
      busy: sending == JobAction.resume,
      onPressed: () => run(JobAction.resume),
    ),
    JobStatus.inProgress => (
      label: l10n.completeJob,
      busyLabel: null,
      icon: LucideIcons.circleCheck,
      busy: false,
      onPressed: () => run(JobAction.complete),
    ),
    _ => (
      label: l10n.openJob,
      busyLabel: null,
      icon: LucideIcons.chevronRight,
      busy: false,
      onPressed: open,
    ),
  };
}

/// Day progress from GET /summary: to do, in progress and paused, plus the
/// month's completions.
class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.summary});

  final AsyncValue<DaySummary> summary;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final s = summary.value;
    if (s == null) {
      if (summary.hasError) return const SizedBox.shrink();
      return const Row(
        children: [
          Expanded(child: SkeletonBox(height: 64, radius: AppRadius.card)),
          SizedBox(width: AppSpacing.sm),
          Expanded(child: SkeletonBox(height: 64, radius: AppRadius.card)),
          SizedBox(width: AppSpacing.sm),
          Expanded(child: SkeletonBox(height: 64, radius: AppRadius.card)),
        ],
      );
    }
    final colors = context.statusColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(
            l10n.dayProgressLabel,
            style: Theme.of(context).textTheme.titleSmall,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            Expanded(
              child: _StatTile(
                value: s.toDo,
                label: l10n.statToDo,
                color: colors.dispatched.foreground,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: _StatTile(
                value: s.inProgress,
                label: l10n.statInProgress,
                color: colors.inProgress.foreground,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: _StatTile(
                value: s.paused,
                label: l10n.statPaused,
                color: colors.paused.foreground,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            Icon(
              LucideIcons.circleCheck,
              size: 16,
              color: colors.completed.foreground,
            ),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: Text(
                l10n.completedThisMonth(s.completedThisMonth),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.value,
    required this.label,
    required this.color,
  });

  final int value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      container: true,
      label: '$label: $value',
      excludeSemantics: true,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.md,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$value',
                style: theme.textTheme.headlineSmall?.copyWith(color: color),
              ),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TodayHeader extends StatelessWidget {
  const _TodayHeader({required this.firstName, required this.now});

  final String firstName;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final brand = context.brandColors;
    final theme = Theme.of(context);

    // Generators photo behind a brand-red fade: the white text sits on the red side.
    return PhotoHeader(
      image: AppImages.todayHeader,
      tone: PhotoHeaderTone.brand,
      curvedBottom: true,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.sm,
            AppSpacing.md,
            AppSpacing.xl + AppSpacing.sm,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const BrandLogo(onColour: true, height: 44),
                  const Spacer(),
                  PhotoIconButton(
                    tooltip: l10n.openProfile,
                    icon: LucideIcons.user,
                    onPressed: () => context.push(AppRoutes.profile),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              Semantics(
                header: true,
                child: Text(
                  greeting(l10n, firstName, now),
                  style: theme.textTheme.headlineSmall?.copyWith(color: brand.onHeader, fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(AppFormat.headerDate(now), style: theme.textTheme.bodyLarge?.copyWith(color: brand.onHeader)),
            ],
          ),
        ),
      ),
    );
  }
}
