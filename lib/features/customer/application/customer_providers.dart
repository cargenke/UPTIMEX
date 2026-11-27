import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show AsyncNotifierProviderFamily;
import 'package:uptimex/core/errors/result.dart';
import 'package:uptimex/core/network/network_monitor.dart';
import 'package:uptimex/core/state/cached_then_fresh.dart';
import 'package:uptimex/features/customer/data/customer_api.dart';
import 'package:uptimex/features/customer/domain/customer_models.dart';

/// Online as far as the phone knows. Customers can read cached data offline, but
/// every send (request, message) needs a connection (no offline queue in v1).
final customerOnlineProvider = Provider<bool>((ref) {
  final device = ref.watch(deviceOnlineProvider).value ?? true;
  final reachable = ref.watch(reachabilityProvider) ?? true;
  return device && reachable;
});

class CustomerMeController extends CachedThenFresh<CustomerMe> {
  @override
  Future<CachedCopy<CustomerMe>?> readCache() => ref.read(customerApiProvider).cachedMe();

  @override
  Future<Result<CustomerMe>> fetch() => ref.read(customerApiProvider).me();
}

/// GET /me: product lines, request types and quick links.
final customerMeProvider = AsyncNotifierProvider<CustomerMeController, CustomerMe>(CustomerMeController.new);

class OverviewController extends CachedThenFresh<CustomerOverview> {
  @override
  Future<CachedCopy<CustomerOverview>?> readCache() => ref.read(customerApiProvider).cachedOverview();

  @override
  Future<Result<CustomerOverview>> fetch() => ref.read(customerApiProvider).overview();
}

/// GET /overview (Home).
final overviewProvider = AsyncNotifierProvider<OverviewController, CustomerOverview>(OverviewController.new);

class UnitController extends CachedThenFresh<EquipmentDetail> {
  UnitController(this.id);

  final String id;

  @override
  Future<CachedCopy<EquipmentDetail>?> readCache() => ref.read(customerApiProvider).cachedUnit(id);

  @override
  Future<Result<EquipmentDetail>> fetch() => ref.read(customerApiProvider).unit(id);
}

/// GET /equipment/{id}.
final AsyncNotifierProviderFamily<UnitController, EquipmentDetail, String> unitProvider = AsyncNotifierProvider
    .autoDispose
    .family<UnitController, EquipmentDetail, String>(UnitController.new);

class RequestDetailController extends CachedThenFresh<RequestDetail> {
  RequestDetailController(this.id);

  final String id;

  @override
  Future<CachedCopy<RequestDetail>?> readCache() => ref.read(customerApiProvider).cachedRequest(id);

  @override
  Future<Result<RequestDetail>> fetch() => ref.read(customerApiProvider).request(id);

  /// Shows the request the server sent back (after a reply).
  void show(RequestDetail d) => state = AsyncData(d);
}

/// GET /requests/{id}.
final AsyncNotifierProviderFamily<RequestDetailController, RequestDetail, String> requestDetailProvider =
    AsyncNotifierProvider.autoDispose.family<RequestDetailController, RequestDetail, String>(
      RequestDetailController.new,
    );

/// A list loaded page by page.
@immutable
class PagedList<T> {
  const PagedList({required this.items, required this.meta, this.loadingMore = false, this.extra});

  final List<T> items;
  final PageMeta meta;
  final bool loadingMore;

  /// Per-list extras: the fleet for equipment, the open count for requests.
  final Object? extra;

  bool get hasMore => meta.hasMore;

  PagedList<T> copyWith({List<T>? items, PageMeta? meta, bool? loadingMore}) => PagedList(
    items: items ?? this.items,
    meta: meta ?? this.meta,
    loadingMore: loadingMore ?? this.loadingMore,
    extra: extra,
  );
}

/// Page 1 is cached (read-only offline); later pages load on scroll.
abstract class PagedController<T> extends CachedThenFresh<PagedList<T>> {
  Future<Result<PagedList<T>>> fetchPage(int page);

  @override
  Future<Result<PagedList<T>>> fetch() => fetchPage(1);

  Future<void> loadMore() async {
    final current = state.value;
    if (current == null || !current.hasMore || current.loadingMore) return;
    state = AsyncData(current.copyWith(loadingMore: true));
    final r = await fetchPage(current.meta.currentPage + 1);
    if (!ref.mounted) return;
    state = AsyncData(switch (r) {
      Ok(:final value) => current.copyWith(items: [...current.items, ...value.items], meta: value.meta),
      // Kept as is; scrolling to the end tries again.
      Err() => current.copyWith(loadingMore: false),
    });
  }
}

/// What the equipment list shows.
@immutable
class EquipmentFilter {
  const EquipmentFilter({this.line, this.query = ''});

  /// A fleet `key`, or null for all lines.
  final String? line;
  final String query;

  bool get isPlain => (line == null || line!.isEmpty) && query.trim().isEmpty;

  @override
  bool operator ==(Object other) => other is EquipmentFilter && other.line == line && other.query == query;

  @override
  int get hashCode => Object.hash(line, query);
}

class EquipmentListController extends PagedController<EquipmentUnit> {
  EquipmentListController(this.filter);

  final EquipmentFilter filter;

  static PagedList<EquipmentUnit> _page(EquipmentPage p) => PagedList(items: p.units, meta: p.meta, extra: p.fleet);

  @override
  Future<CachedCopy<PagedList<EquipmentUnit>>?> readCache() async {
    if (!filter.isPlain) return null;
    final c = await ref.read(customerApiProvider).cachedEquipment();
    return c == null ? null : (value: _page(c.value), storedAt: c.storedAt);
  }

  @override
  Future<Result<PagedList<EquipmentUnit>>> fetchPage(int page) async =>
      (await ref.read(customerApiProvider).equipment(line: filter.line, query: filter.query, page: page)).map(_page);
}

/// GET /equipment, by filter. `extra` is the fleet (`List<FleetRow>`).
final AsyncNotifierProviderFamily<EquipmentListController, PagedList<EquipmentUnit>, EquipmentFilter>
equipmentListProvider = AsyncNotifierProvider.autoDispose
    .family<EquipmentListController, PagedList<EquipmentUnit>, EquipmentFilter>(EquipmentListController.new);

/// The two tabs of My requests.
enum RequestsTab { open, closed }

class RequestsListController extends PagedController<RequestSummary> {
  RequestsListController(this.tab);

  final RequestsTab tab;

  bool get open => tab == RequestsTab.open;

  static PagedList<RequestSummary> _page(RequestsPage p) => PagedList(items: p.items, meta: p.meta, extra: p.openCount);

  @override
  Future<CachedCopy<PagedList<RequestSummary>>?> readCache() async {
    final c = await ref.read(customerApiProvider).cachedRequests(open: open);
    return c == null ? null : (value: _page(c.value), storedAt: c.storedAt);
  }

  @override
  Future<Result<PagedList<RequestSummary>>> fetchPage(int page) async =>
      (await ref.read(customerApiProvider).requests(open: open, page: page)).map(_page);
}

/// GET /requests?show=open|closed. `extra` is `open_count` (int).
final AsyncNotifierProviderFamily<RequestsListController, PagedList<RequestSummary>, RequestsTab> requestsListProvider =
    AsyncNotifierProvider.family<RequestsListController, PagedList<RequestSummary>, RequestsTab>(
      RequestsListController.new,
    );

/// The Requests tab badge.
final openRequestsCountProvider = Provider<int>((ref) {
  final fromList = ref.watch(requestsListProvider(RequestsTab.open)).value?.extra;
  if (fromList is int) return fromList;
  return ref.watch(overviewProvider).value?.openRequests ?? 0;
});

/// After a request is raised or answered, the lists and Home show it.
void refreshCustomerLists(WidgetRef ref) {
  unawaited(ref.read(overviewProvider.notifier).refresh());
  for (final tab in RequestsTab.values) {
    unawaited(ref.read(requestsListProvider(tab).notifier).refresh());
  }
}
