import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:uptimex/core/theme/app_tokens.dart';
import 'package:uptimex/core/widgets/empty_state.dart';
import 'package:uptimex/core/widgets/error_view.dart';
import 'package:uptimex/core/widgets/skeleton.dart';
import 'package:uptimex/features/customer/application/customer_providers.dart';
import 'package:uptimex/features/customer/presentation/customer_widgets.dart';
import 'package:uptimex/features/customer/presentation/raise_request_screen.dart';
import 'package:uptimex/l10n/app_localizations.dart';
import 'package:uptimex/router.dart';

/// My requests: Open and Closed tabs, 20 a page, newest first, and "Request help".
class RequestsScreen extends ConsumerWidget {
  const RequestsScreen({this.showClosed = false, super.key});

  /// Opens on the Closed list (e.g. from Home's "Done in 90 days").
  final bool showClosed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return DefaultTabController(
      length: 2,
      initialIndex: showClosed ? 1 : 0,
      child: Scaffold(
        floatingActionButton: FloatingActionButton.extended(
          key: const Key('requests.requestHelp'),
          onPressed: () => openRequestHelp(context, ref),
          icon: const Icon(LucideIcons.lifeBuoy),
          label: Text(l10n.requestHelp),
        ),
        appBar: AppBar(
          title: Text(l10n.navRequests),
          bottom: TabBar(
            tabs: [
              Tab(key: const Key('requests.tab.open'), text: l10n.requestsOpenTab),
              Tab(key: const Key('requests.tab.closed'), text: l10n.requestsClosedTab),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            _RequestsList(tab: RequestsTab.open),
            _RequestsList(tab: RequestsTab.closed),
          ],
        ),
      ),
    );
  }
}

class _RequestsList extends ConsumerWidget {
  const _RequestsList({required this.tab});

  final RequestsTab tab;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final list = ref.watch(requestsListProvider(tab));
    final provider = requestsListProvider(tab);
    return NotificationListener<ScrollNotification>(
      onNotification: (n) {
        if (n.metrics.extentAfter < 400) unawaited(ref.read(provider.notifier).loadMore());
        return false;
      },
      child: RefreshIndicator(
        onRefresh: () => ref.read(provider.notifier).refresh(),
        child: ListView(
          key: Key('requests.${tab.name}'),
          physics: const AlwaysScrollableScrollPhysics(),
          // Room at the bottom so "Request help" never covers the last request.
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.lg + 72),
          children: [
            const CustomerOfflineBanner(),
            ...switch (list) {
              AsyncValue(value: final p?) when p.items.isEmpty => [
                EmptyState(
                  icon: LucideIcons.messagesSquare,
                  title: tab == RequestsTab.open ? l10n.requestsEmptyOpen : l10n.requestsEmptyClosed,
                ),
              ],
              AsyncValue(value: final p?) => [
                for (final r in p.items)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: RequestTile(request: r, onTap: () => context.push(AppRoutes.customerRequest(r.id))),
                  ),
                if (p.loadingMore)
                  const Padding(
                    padding: EdgeInsets.all(AppSpacing.lg),
                    child: Center(child: CircularProgressIndicator()),
                  ),
              ],
              AsyncValue(error: final e?) => [ErrorView(error: e, onRetry: () => ref.invalidate(provider))],
              _ => const [SkeletonJobCard(), SizedBox(height: AppSpacing.md), SkeletonJobCard()],
            },
          ],
        ),
      ),
    );
  }
}
