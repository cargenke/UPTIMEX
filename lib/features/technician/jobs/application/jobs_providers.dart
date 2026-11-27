import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show AsyncNotifierProviderFamily, ProviderFamily;
import 'package:uptimex/core/errors/failure.dart';
import 'package:uptimex/core/errors/result.dart';
import 'package:uptimex/core/state/cached_then_fresh.dart';
import 'package:uptimex/data/repositories/jobs_repository_impl.dart';
import 'package:uptimex/domain/entities/job.dart';
import 'package:uptimex/domain/entities/job_detail.dart';
import 'package:uptimex/domain/repositories/jobs_repository.dart';
import 'package:uptimex/domain/sync/overlay.dart';
import 'package:uptimex/features/technician/sync/application/sync_providers.dart';

/// GET /summary.
class SummaryController extends CachedThenFresh<DaySummary> {
  JobsRepository get _repo => ref.read(jobsRepositoryProvider);

  @override
  Future<Cached<DaySummary>?> readCache() => _repo.cachedSummary();

  @override
  Future<Result<DaySummary>> fetch() => _repo.summary();
}

final summaryProvider = AsyncNotifierProvider<SummaryController, DaySummary>(SummaryController.new);

/// GET /jobs/{id} (server or cached copy, without unsent changes). Most screens
/// want [jobDetailProvider].
class JobDetailController extends CachedThenFresh<JobDetail> {
  JobDetailController(this.id);

  final String id;

  JobsRepository get _repo => ref.read(jobsRepositoryProvider);

  @override
  Future<Cached<JobDetail>?> readCache() => _repo.cachedJob(id);

  @override
  Future<Result<JobDetail>> fetch() => _repo.job(id);
}

final AsyncNotifierProviderFamily<JobDetailController, JobDetail, String> jobDetailBaseProvider = AsyncNotifierProvider
    .autoDispose
    .family<JobDetailController, JobDetail, String>(JobDetailController.new);

/// The job as the technician should see it: the server's copy with the unsent
/// changes applied (started, paused, parts added ... while offline).
final ProviderFamily<AsyncValue<JobDetail>, String> jobDetailProvider = Provider.autoDispose
    .family<AsyncValue<JobDetail>, String>((ref, id) {
      final base = ref.watch(jobDetailBaseProvider(id));
      final pending = ref.watch(outboxProvider).value ?? const [];
      return base.whenData((d) => applyPending(d, pending));
    });

@immutable
class JobsListState {
  const JobsListState({
    required this.items,
    required this.page,
    required this.hasMore,
    this.loadingMore = false,
    this.loadMoreError,
  });

  factory JobsListState.fromPage(Paged<Job> p) =>
      JobsListState(items: p.items, page: p.currentPage, hasMore: p.hasMore);

  final List<Job> items;
  final int page;
  final bool hasMore;
  final bool loadingMore;

  /// A failure loading the next page. The loaded items stay visible.
  final Failure? loadMoreError;

  JobsListState copyWith({
    List<Job>? items,
    int? page,
    bool? hasMore,
    bool? loadingMore,
    Failure? loadMoreError,
    bool clearError = false,
  }) => JobsListState(
    items: items ?? this.items,
    page: page ?? this.page,
    hasMore: hasMore ?? this.hasMore,
    loadingMore: loadingMore ?? this.loadingMore,
    loadMoreError: clearError ? null : (loadMoreError ?? this.loadMoreError),
  );
}

/// A paginated job list (active or history). The first page is cached.
class JobsListController extends CachedThenFresh<JobsListState> {
  JobsListController(this.filter);

  final JobFilter filter;

  JobsRepository get _repo => ref.read(jobsRepositoryProvider);

  @override
  Future<Cached<JobsListState>?> readCache() async {
    final c = await _repo.cachedJobs(filter);
    return c == null ? null : (value: JobsListState.fromPage(c.value), storedAt: c.storedAt);
  }

  @override
  Future<Result<JobsListState>> fetch() async => switch (await _repo.jobs(filter)) {
    Ok(:final value) => Ok(JobsListState.fromPage(value)),
    Err(:final failure) => Err(failure),
  };

  Future<void> loadMore() async {
    final current = state.value;
    if (current == null || !current.hasMore || current.loadingMore) return;
    state = AsyncData(current.copyWith(loadingMore: true, clearError: true));
    final result = await _repo.jobs(filter, page: current.page + 1);
    if (!ref.mounted) return;
    switch (result) {
      case Ok(:final value):
        final seen = current.items.map((j) => j.id).toSet();
        state = AsyncData(
          JobsListState(
            items: [...current.items, ...value.items.where((j) => !seen.contains(j.id))],
            page: value.currentPage,
            hasMore: value.hasMore,
          ),
        );
      case Err(:final failure):
        state = AsyncData(current.copyWith(loadingMore: false, loadMoreError: failure));
    }
  }
}

final AsyncNotifierProviderFamily<JobsListController, JobsListState, JobFilter> jobsListProvider =
    AsyncNotifierProvider.family<JobsListController, JobsListState, JobFilter>(JobsListController.new);

/// The list as the technician should see it: unsent status changes applied, and
/// in the active list, jobs completed offline taken out.
final ProviderFamily<AsyncValue<JobsListState>, JobFilter> jobsListViewProvider =
    Provider.family<AsyncValue<JobsListState>, JobFilter>((ref, filter) {
      final list = ref.watch(jobsListProvider(filter));
      final pending = ref.watch(outboxProvider).value ?? const [];
      if (pending.isEmpty) return list;
      return list.whenData((s) {
        final items = [for (final j in s.items) applyPendingToJob(j, pending)];
        return s.copyWith(
          items: filter == JobFilter.active ? items.where((j) => !j.status.isReadOnly).toList() : items,
        );
      });
    });

/// Refreshes everything the Today screen shows.
Future<void> refreshToday(WidgetRef ref) => Future.wait([
  ref.read(jobsListProvider(JobFilter.active).notifier).refresh(),
  ref.read(summaryProvider.notifier).refresh(),
]);

/// After the server accepted a change to [jobId]: reload what shows it.
void invalidateJob(Ref ref, String jobId) => ref
  ..invalidate(jobDetailBaseProvider(jobId))
  ..invalidate(jobsListProvider(JobFilter.active))
  ..invalidate(jobsListProvider(JobFilter.history))
  ..invalidate(summaryProvider);
