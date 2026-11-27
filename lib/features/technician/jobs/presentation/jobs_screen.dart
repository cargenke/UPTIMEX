import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:uptimex/core/errors/failure_messages.dart';
import 'package:uptimex/core/theme/app_images.dart';
import 'package:uptimex/core/theme/app_tokens.dart';
import 'package:uptimex/core/utils/clock.dart';
import 'package:uptimex/core/utils/insets.dart';
import 'package:uptimex/core/widgets/empty_state.dart';
import 'package:uptimex/core/widgets/error_view.dart';
import 'package:uptimex/core/widgets/photo_header.dart';
import 'package:uptimex/core/widgets/skeleton.dart';
import 'package:uptimex/domain/repositories/jobs_repository.dart';
import 'package:uptimex/features/technician/app_shell.dart';
import 'package:uptimex/features/technician/jobs/application/jobs_providers.dart';
import 'package:uptimex/features/technician/jobs/presentation/widgets/job_cards.dart';
import 'package:uptimex/features/technician/sync/presentation/sync_banner.dart';
import 'package:uptimex/l10n/app_localizations.dart';
import 'package:uptimex/router.dart';

/// Jobs: Active and History tabs, paginated, with pull to refresh.
class JobsScreen extends StatefulWidget {
  const JobsScreen({super.key});

  @override
  State<JobsScreen> createState() => _JobsScreenState();
}

class _JobsScreenState extends State<JobsScreen> with SingleTickerProviderStateMixin {
  late final _tabs = TabController(length: 2, vsync: this)..addListener(_onTab);
  int _tab = 0;

  void _onTab() {
    if (_tabs.index != _tab) setState(() => _tab = _tabs.index);
  }

  @override
  void dispose() {
    _tabs
      ..removeListener(_onTab)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      body: PageBackground(
        child: Column(
          children: [
            // The photo follows the tab: a technician at work (Active), machinery (History).
            PhotoHeader(
              image: _tab == 0 ? AppImages.activeJobsHeader : AppImages.historyHeader,
              tone: PhotoHeaderTone.light,
              child: SafeArea(
                bottom: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.md, AppSpacing.xl),
                      child: Row(
                        children: [
                          Expanded(
                            child: Semantics(
                              header: true,
                              child: Text(
                                l10n.jobsTitle,
                                style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700),
                              ),
                            ),
                          ),
                          PhotoIconButton(
                            tooltip: l10n.openProfile,
                            icon: LucideIcons.user,
                            onPressed: () => context.push(AppRoutes.profile),
                          ),
                        ],
                      ),
                    ),
                    TabBar(
                      controller: _tabs,
                      tabs: [
                        Tab(text: l10n.tabActive),
                        Tab(text: l10n.tabHistory),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, 0),
              child: SyncBanner(),
            ),
            Expanded(
              child: TabBarView(
                controller: _tabs,
                children: const [
                  _JobsTab(filter: JobFilter.active),
                  _JobsTab(filter: JobFilter.history),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _JobsTab extends ConsumerStatefulWidget {
  const _JobsTab({required this.filter});

  final JobFilter filter;

  @override
  ConsumerState<_JobsTab> createState() => _JobsTabState();
}

class _JobsTabState extends ConsumerState<_JobsTab> with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  bool _onScroll(ScrollNotification n) {
    if (n.metrics.extentAfter < 400) {
      unawaited(ref.read(jobsListProvider(widget.filter).notifier).loadMore());
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final l10n = AppLocalizations.of(context);
    final provider = jobsListProvider(widget.filter);
    // With unsent status changes applied (and jobs completed offline out of Active).
    final async = ref.watch(jobsListViewProvider(widget.filter));
    final now = ref.watch(clockProvider)();
    Future<void> refresh() => ref.read(provider.notifier).refresh();

    final padding = const EdgeInsets.fromLTRB(
      AppSpacing.lg,
      AppSpacing.lg,
      AppSpacing.lg,
      AppSpacing.xl,
    ).withSafeBottom(context);

    return RefreshIndicator(
      onRefresh: refresh,
      child: async.when(
        skipLoadingOnRefresh: true,
        loading: () => ListView.separated(
          padding: padding,
          itemCount: 4,
          separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
          itemBuilder: (_, _) => const SkeletonJobCard(),
        ),
        error: (e, _) => ListView(
          padding: padding,
          children: [ErrorView(error: e, onRetry: refresh)],
        ),
        data: (state) {
          if (state.items.isEmpty) {
            final history = widget.filter == JobFilter.history;
            return ListView(
              padding: padding,
              children: [
                const SizedBox(height: AppSpacing.xl),
                EmptyState(
                  icon: history ? LucideIcons.history : LucideIcons.clipboardList,
                  title: history ? l10n.noHistoryTitle : l10n.noActiveJobsTitle,
                  detail: history ? l10n.noHistoryDetail : l10n.noActiveJobsDetail,
                ),
              ],
            );
          }
          return NotificationListener<ScrollNotification>(
            onNotification: _onScroll,
            child: ListView.separated(
              padding: padding,
              itemCount: state.items.length + 1,
              separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
              itemBuilder: (context, i) {
                if (i == state.items.length) {
                  if (state.loadingMore) {
                    return const Padding(
                      padding: EdgeInsets.all(AppSpacing.lg),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }
                  if (state.loadMoreError case final f?) {
                    return ListTile(
                      leading: const Icon(LucideIcons.circleAlert),
                      title: Text(l10n.loadMoreFailed),
                      subtitle: Text(f.message(l10n)),
                      trailing: TextButton(
                        onPressed: () => ref.read(provider.notifier).loadMore(),
                        child: Text(l10n.retry),
                      ),
                    );
                  }
                  return const SizedBox.shrink();
                }
                final job = state.items[i];
                return JobListCard(
                  key: ValueKey('jobs.${job.id}'),
                  job: job,
                  now: now,
                  onTap: () => openJob(context, ref, job.id),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
