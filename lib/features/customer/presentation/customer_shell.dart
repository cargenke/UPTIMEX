import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:uptimex/features/customer/application/customer_providers.dart';
import 'package:uptimex/l10n/app_localizations.dart';

/// The customer's bottom navigation: Home, Equipment (or Order parts for a
/// customer with no equipment), Requests (badge: open requests) and Profile.
class CustomerShell extends ConsumerWidget {
  const CustomerShell({required this.shell, super.key});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final partsOnly = ref.watch(customerMeProvider).value?.partsByProductLine ?? false;
    final open = ref.watch(openRequestsCountProvider);
    return Scaffold(
      body: shell,
      bottomNavigationBar: NavigationBar(
        key: const Key('customer.nav'),
        selectedIndex: shell.currentIndex,
        onDestinationSelected: (i) => shell.goBranch(i, initialLocation: i == shell.currentIndex),
        destinations: [
          NavigationDestination(icon: const Icon(LucideIcons.house), label: l10n.navHome),
          if (partsOnly)
            NavigationDestination(icon: const Icon(LucideIcons.package), label: l10n.navOrderParts)
          else
            NavigationDestination(icon: const Icon(LucideIcons.cog), label: l10n.navEquipment),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: open > 0,
              label: Text(open > 99 ? '99+' : '$open'),
              child: const Icon(LucideIcons.messagesSquare),
            ),
            label: l10n.navRequests,
          ),
          NavigationDestination(icon: const Icon(LucideIcons.userRound), label: l10n.navProfile),
        ],
      ),
    );
  }
}
