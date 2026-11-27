import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:uptimex/core/theme/theme_extensions.dart';
import 'package:uptimex/core/widgets/empty_state.dart';
import 'package:uptimex/features/technician/job_details/presentation/job_detail_screen.dart';
import 'package:uptimex/l10n/app_localizations.dart';
import 'package:uptimex/router.dart';

/// Screens at least this wide get a navigation rail and a list + detail layout.
const double kWideBreakpoint = 900;

/// From this width the rail shows its labels.
const double kExtendedRailBreakpoint = 1200;

bool isWideLayout(BuildContext context) => MediaQuery.sizeOf(context).width >= kWideBreakpoint;

/// The job shown in the detail pane on wide screens.
class SelectedJobController extends Notifier<String?> {
  @override
  String? build() => null;

  // ignore: use_setters_to_change_properties, reads as an action at call sites
  void select(String? jobId) => state = jobId;
}

final selectedJobProvider = NotifierProvider<SelectedJobController, String?>(SelectedJobController.new);

/// Opens a job: in the detail pane on wide screens, full screen on phones.
void openJob(BuildContext context, WidgetRef ref, String jobId) {
  if (isWideLayout(context)) {
    ref.read(selectedJobProvider.notifier).select(jobId);
  } else {
    unawaited(context.push(AppRoutes.job(jobId)));
  }
}

/// The signed-in layout. Phones: [body] with a bottom navigation bar.
/// Wide screens (>= 900 px): a navigation rail, [body] as a list column, and the
/// selected job beside it, rather than a stretched phone layout.
class AppShell extends ConsumerWidget {
  const AppShell({required this.currentIndex, required this.onSelect, required this.body, super.key});

  final int currentIndex;
  final ValueChanged<int> onSelect;
  final Widget body;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final width = MediaQuery.sizeOf(context).width;

    if (width < kWideBreakpoint) {
      return Scaffold(
        body: body,
        bottomNavigationBar: NavigationBar(
          selectedIndex: currentIndex,
          onDestinationSelected: onSelect,
          destinations: [
            NavigationDestination(icon: const Icon(LucideIcons.house), label: l10n.navToday),
            NavigationDestination(icon: const Icon(LucideIcons.briefcase), label: l10n.navJobs),
          ],
        ),
      );
    }

    final selected = ref.watch(selectedJobProvider);
    final border = context.brandColors.border;
    // The list keeps a readable width; the detail pane takes the rest.
    final listWidth = (width * 0.38).clamp(360.0, 480.0);
    return Scaffold(
      body: Row(
        children: [
          NavigationRail(
            key: const Key('shell.rail'),
            extended: width >= kExtendedRailBreakpoint,
            selectedIndex: currentIndex,
            onDestinationSelected: onSelect,
            labelType: width >= kExtendedRailBreakpoint ? NavigationRailLabelType.none : NavigationRailLabelType.all,
            destinations: [
              NavigationRailDestination(icon: const Icon(LucideIcons.house), label: Text(l10n.navToday)),
              NavigationRailDestination(icon: const Icon(LucideIcons.briefcase), label: Text(l10n.navJobs)),
            ],
          ),
          VerticalDivider(width: 1, color: border),
          SizedBox(width: listWidth, child: body),
          VerticalDivider(width: 1, color: border),
          Expanded(
            child: selected == null
                ? Center(
                    child: EmptyState(
                      key: const Key('shell.noSelection'),
                      icon: LucideIcons.panelRight,
                      title: l10n.selectJobHint,
                    ),
                  )
                : JobDetailScreen(
                    key: ValueKey('pane.$selected'),
                    jobId: selected,
                    onClose: () => ref.read(selectedJobProvider.notifier).select(null),
                  ),
          ),
        ],
      ),
    );
  }
}
