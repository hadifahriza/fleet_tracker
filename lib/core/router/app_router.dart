import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../features/auth/domain/entities/user_session.dart';
import '../../features/auth/presentation/controllers/auth_controller.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/dispatch/presentation/pages/assign_stops_page.dart';
import '../../features/driver/presentation/pages/drive_page.dart';
import '../../features/driver/presentation/pages/driver_login_page.dart';
import '../../features/geofence/presentation/pages/geofence_editor_page.dart';
import '../../features/geofence/presentation/pages/geofence_list_page.dart';
import '../../features/reports/presentation/pages/daily_report_page.dart';
import '../../features/routes_history/presentation/pages/route_history_page.dart';
import '../../features/settings/presentation/pages/settings_page.dart';
import '../../features/tracking/presentation/pages/live_map_page.dart';
import 'app_gate.dart';
import 'app_routes.dart';
import 'home_shell.dart';

part 'app_router.g.dart';

/// go_router configuration. The guard lives in [GoRouter.redirect] and
/// follows [appGateProvider]: no screen behind the sign in can be reached
/// (or start a tracking connection) without a session, admins only reach
/// the admin screens, and drivers only the driver ones.
@Riverpod(keepAlive: true)
GoRouter appRouter(Ref ref) {
  final gate = ValueNotifier<AppGate>(ref.read(appGateProvider));
  ref
    ..listen(appGateProvider, (_, next) => gate.value = next)
    ..onDispose(gate.dispose);

  final rootNavigator = GlobalKey<NavigatorState>();
  final router = GoRouter(
    navigatorKey: rootNavigator,
    initialLocation: AppRoutes.map,
    refreshListenable: gate,
    redirect: (context, state) => redirectFor(
      gate.value,
      state.matchedLocation,
      driverSignIn: ref.read(authControllerProvider).role == UserRole.driver,
    ),
    routes: [
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginPage(),
        routes: [
          GoRoute(
            path: 'driver',
            builder: (context, state) => const DriverLoginPage(),
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.drive,
        builder: (context, state) => const DrivePage(),
        routes: [
          GoRoute(
            path: 'settings',
            builder: (context, state) => const SettingsPage(),
          ),
        ],
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => HomeShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.map,
                builder: (context, state) => const LiveMapPage(),
                routes: [
                  // Full screen: the stop list needs the height.
                  GoRoute(
                    path: 'stops/:vehicleId',
                    parentNavigatorKey: rootNavigator,
                    builder: (context, state) => AssignStopsPage(
                      vehicleId: state.pathParameters['vehicleId']!,
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.history,
                builder: (context, state) => RouteHistoryPage(
                  initialVehicleId: state.uri.queryParameters['vehicle'],
                ),
                routes: [
                  // Full screen: the report is a list, not a map overlay.
                  GoRoute(
                    path: 'report',
                    parentNavigatorKey: rootNavigator,
                    builder: (context, state) => const DailyReportPage(),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.zones,
                builder: (context, state) => const GeofenceListPage(),
                routes: [
                  // The editor covers the tab bar: drawing needs the space.
                  GoRoute(
                    path: 'new',
                    parentNavigatorKey: rootNavigator,
                    builder: (context, state) => const GeofenceEditorPage(),
                  ),
                  GoRoute(
                    path: ':id',
                    parentNavigatorKey: rootNavigator,
                    builder: (context, state) =>
                        GeofenceEditorPage(zoneId: state.pathParameters['id']),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.settings,
                builder: (context, state) => const SettingsPage(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
}
