import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uptimex/features/auth/application/auth_controller.dart';
import 'package:uptimex/features/auth/presentation/login_screen.dart';
import 'package:uptimex/features/auth/presentation/splash_screen.dart';
import 'package:uptimex/features/customer/presentation/account_screens.dart';
import 'package:uptimex/features/customer/presentation/amc_screen.dart';
import 'package:uptimex/features/customer/presentation/customer_home_screen.dart';
import 'package:uptimex/features/customer/presentation/customer_profile_screen.dart';
import 'package:uptimex/features/customer/presentation/customer_shell.dart';
import 'package:uptimex/features/customer/presentation/equipment_screen.dart';
import 'package:uptimex/features/customer/presentation/order_parts_screen.dart';
import 'package:uptimex/features/customer/presentation/raise_request_screen.dart';
import 'package:uptimex/features/customer/presentation/request_actions.dart';
import 'package:uptimex/features/customer/presentation/request_detail_screen.dart';
import 'package:uptimex/features/customer/presentation/requests_screen.dart';
import 'package:uptimex/features/customer/presentation/unit_screen.dart';
import 'package:uptimex/features/technician/app_shell.dart';
import 'package:uptimex/features/technician/home_today/presentation/today_screen.dart';
import 'package:uptimex/features/technician/job_details/presentation/job_detail_screen.dart';
import 'package:uptimex/features/technician/jobs/presentation/jobs_screen.dart';
import 'package:uptimex/features/technician/parts/presentation/parts_catalogue_screen.dart';
import 'package:uptimex/features/technician/report/presentation/completion_wizard_screen.dart';
import 'package:uptimex/features/technician/settings/presentation/profile_screen.dart';
import 'package:uptimex/features/technician/signature/presentation/signature_screen.dart';
import 'package:uptimex/features/technician/sync/presentation/sync_screen.dart';

/// Two route trees, one per role: technician under [technicianPrefix], customer
/// under [customerPrefix]. The guard keeps each role in its own tree.
abstract final class AppRoutes {
  static const technicianPrefix = '/t/';
  static const customerPrefix = '/c/';

  static const splash = '/splash';
  static const login = '/login';

  // Technician.
  static const today = '/t/today';
  static const jobs = '/t/jobs';
  static const profile = '/t/profile';
  static const sync = '/t/sync';
  static const jobDetail = '/t/job/:id';
  static const jobPartsPath = '/t/job/:id/parts';
  static const jobSignaturePath = '/t/job/:id/signature';
  static const jobCompletePath = '/t/job/:id/complete';

  // Customer.
  static const customerHome = '/c/home';
  static const customerEquipment = '/c/equipment';
  static const customerRequests = '/c/requests';
  static const customerProfile = '/c/profile';
  static const customerOrderParts = '/c/order-parts';
  static const customerUnitPath = '/c/unit/:id';
  static const customerRaisePath = '/c/unit/:id/raise/:type';
  static const customerRequestPath = '/c/request/:id';
  static const customerRequestHelpPath = '/c/request-help';
  static const customerAmcPath = '/c/unit/:id/amc';
  static const customerUnitsPath = '/c/unit/:id/units';
  static const customerOrderUnits = '/c/order-units';
  static const customerFeedbackPath = '/c/request/:id/feedback';
  static const customerPassword = '/c/password';
  static const customerDevices = '/c/devices';

  static String customerAmc(String unitId) => '${customerUnit(unitId)}/amc';
  static String customerUnitsOn(String unitId) => '${customerUnit(unitId)}/units';
  static String customerFeedback(String requestId) => '${customerRequest(requestId)}/feedback';

  static String customerUnit(String id) => '/c/unit/${Uri.encodeComponent(id)}';
  static String customerRaise(String unitId, String type) =>
      '${customerUnit(unitId)}/raise/${Uri.encodeComponent(type)}';
  static String customerRequest(String id) => '/c/request/${Uri.encodeComponent(id)}';

  /// "Request help" (the web portal's requests/new); [unit] and [type] fill it in.
  static String customerRequestHelp({String? unit, String? type}) {
    final query = {'unit': ?unit, 'type': ?type};
    return Uri(path: customerRequestHelpPath, queryParameters: query.isEmpty ? null : query).toString();
  }

  /// My requests, on the Open or Closed list.
  static String customerRequestsShowing({required bool closed}) =>
      Uri(path: customerRequests, queryParameters: {'show': closed ? 'closed' : 'open'}).toString();
  static String customerEquipmentOnLine(String line) =>
      Uri(path: customerEquipment, queryParameters: {'line': line}).toString();

  static String job(String id) => '/t/job/${Uri.encodeComponent(id)}';
  static String jobParts(String id) => '${job(id)}/parts';
  static String jobSignature(String id) => '${job(id)}/signature';
  static String jobComplete(String id) => '${job(id)}/complete';
}

/// Auth and role guard, kept as a pure function so it is easy to unit test.
/// A signed-in role can only open its own tree; anything else (login, splash,
/// the other role's routes) goes to that role's home.
String? authRedirect(AuthState auth, String location) {
  bool inTree(String prefix) => location.startsWith(prefix);
  return switch (auth) {
    AuthRestoring() => location == AppRoutes.splash ? null : AppRoutes.splash,
    Unauthenticated() => location == AppRoutes.login ? null : AppRoutes.login,
    Authenticated() => inTree(AppRoutes.technicianPrefix) ? null : AppRoutes.today,
    CustomerSignedIn() => inTree(AppRoutes.customerPrefix) ? null : AppRoutes.customerHome,
  };
}

final _rootKey = GlobalKey<NavigatorState>(debugLabel: 'root');

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ValueNotifier<AuthState>(ref.read(authControllerProvider));
  ref.listen(authControllerProvider, (_, next) => authState.value = next);

  final router = GoRouter(
    navigatorKey: _rootKey,
    initialLocation: AppRoutes.splash,
    refreshListenable: authState,
    debugLogDiagnostics: kDebugMode,
    redirect: (context, state) => authRedirect(authState.value, state.matchedLocation),
    routes: [
      GoRoute(path: AppRoutes.splash, builder: (_, _) => const SplashScreen()),
      GoRoute(path: AppRoutes.login, builder: (_, _) => const LoginScreen()),
      // ---- Customer tree ----
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => CustomerShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [GoRoute(path: AppRoutes.customerHome, builder: (_, _) => const CustomerHomeScreen())],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.customerEquipment,
                builder: (_, state) => EquipmentTab(initialLine: state.uri.queryParameters['line']),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.customerRequests,
                builder: (_, state) => RequestsScreen(
                  key: ValueKey(state.uri.queryParameters['show']),
                  showClosed: state.uri.queryParameters['show'] == 'closed',
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: AppRoutes.customerProfile, builder: (_, _) => const CustomerProfileScreen())],
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.customerUnitPath,
        parentNavigatorKey: _rootKey,
        builder: (_, state) => UnitScreen(unitId: state.pathParameters['id'] ?? ''),
      ),
      GoRoute(
        path: AppRoutes.customerRaisePath,
        parentNavigatorKey: _rootKey,
        builder: (_, state) =>
            RaiseRequestScreen(unitId: state.pathParameters['id'], type: state.pathParameters['type']),
      ),
      GoRoute(
        path: AppRoutes.customerRequestHelpPath,
        parentNavigatorKey: _rootKey,
        builder: (_, state) => RaiseRequestScreen(
          unitId: state.uri.queryParameters['unit'],
          type: state.uri.queryParameters['type'],
        ),
      ),
      GoRoute(
        path: AppRoutes.customerOrderParts,
        parentNavigatorKey: _rootKey,
        builder: (_, _) => const OrderPartsScreen(),
      ),
      GoRoute(
        path: AppRoutes.customerOrderUnits,
        parentNavigatorKey: _rootKey,
        builder: (_, _) => const OrderPartsScreen(kind: OrderKind.units),
      ),
      GoRoute(
        path: AppRoutes.customerAmcPath,
        parentNavigatorKey: _rootKey,
        builder: (_, state) => AmcScreen(unitId: state.pathParameters['id'] ?? ''),
      ),
      GoRoute(
        path: AppRoutes.customerUnitsPath,
        parentNavigatorKey: _rootKey,
        builder: (_, state) => OrderPartsScreen(kind: OrderKind.units, unitId: state.pathParameters['id']),
      ),
      GoRoute(
        path: AppRoutes.customerFeedbackPath,
        parentNavigatorKey: _rootKey,
        builder: (_, state) => FeedbackScreen(requestId: state.pathParameters['id'] ?? ''),
      ),
      GoRoute(
        path: AppRoutes.customerPassword,
        parentNavigatorKey: _rootKey,
        builder: (_, _) => const ChangePasswordScreen(),
      ),
      GoRoute(
        path: AppRoutes.customerDevices,
        parentNavigatorKey: _rootKey,
        builder: (_, _) => const DevicesScreen(),
      ),
      GoRoute(
        path: AppRoutes.customerRequestPath,
        parentNavigatorKey: _rootKey,
        builder: (_, state) => RequestDetailScreen(requestId: state.pathParameters['id'] ?? ''),
      ),
      // ---- Technician tree ----
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => _HomeShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.today,
                builder: (_, _) => const TodayScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.jobs,
                builder: (_, _) => const JobsScreen(),
              ),
            ],
          ),
        ],
      ),
      // Full-screen routes above the bottom navigation.
      GoRoute(
        path: AppRoutes.jobDetail,
        parentNavigatorKey: _rootKey,
        builder: (_, state) => JobDetailScreen(jobId: state.pathParameters['id'] ?? ''),
      ),
      GoRoute(
        path: AppRoutes.jobPartsPath,
        parentNavigatorKey: _rootKey,
        builder: (_, state) => PartsCatalogueScreen(
          jobId: state.pathParameters['id'] ?? '',
          jobNumber: state.extra is String ? state.extra! as String : null,
        ),
      ),
      GoRoute(
        path: AppRoutes.jobSignaturePath,
        parentNavigatorKey: _rootKey,
        builder: (_, state) => SignatureScreen(jobId: state.pathParameters['id'] ?? ''),
      ),
      GoRoute(
        path: AppRoutes.jobCompletePath,
        parentNavigatorKey: _rootKey,
        builder: (_, state) => CompletionWizardScreen(jobId: state.pathParameters['id'] ?? ''),
      ),
      GoRoute(
        path: AppRoutes.sync,
        parentNavigatorKey: _rootKey,
        builder: (_, _) => const SyncScreen(),
      ),
      GoRoute(
        path: AppRoutes.profile,
        parentNavigatorKey: _rootKey,
        builder: (_, _) => const ProfileScreen(),
      ),
    ],
  );

  ref.onDispose(() {
    router.dispose();
    authState.dispose();
  });
  return router;
});

/// Today and Jobs, inside [AppShell] (bottom bar on phones, rail + detail pane on wide screens).
class _HomeShell extends StatelessWidget {
  const _HomeShell({required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) => AppShell(
    currentIndex: shell.currentIndex,
    onSelect: (i) => shell.goBranch(i, initialLocation: i == shell.currentIndex),
    body: shell,
  );
}
