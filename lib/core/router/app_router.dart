import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../features/auth/presentation/controllers/auth_controller.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/geofence/presentation/pages/geofence_editor_page.dart';
import '../../features/geofence/presentation/pages/geofence_list_page.dart';
import '../../features/reports/presentation/pages/daily_report_page.dart';
import '../../features/routes_history/presentation/pages/route_history_page.dart';
import '../../features/settings/presentation/pages/settings_page.dart';
import '../../features/tracking/presentation/pages/live_map_page.dart';
import 'app_routes.dart';
import 'home_shell.dart';

part 'app_router.g.dart';

/// go_router configuration. The auth guard lives in [GoRouter.redirect], so
/// no screen behind login can be reached (or start a tracking connection)
/// without a session.
@Riverpod(keepAlive: true)
GoRouter appRouter(Ref ref) {
  final signedIn = ValueNotifier<bool>(
    ref.read(authControllerProvider).isSignedIn,
  );
  ref
    ..listen(
      authControllerProvider.select((s) => s.isSignedIn),
      (_, next) => signedIn.value = next,
    )
    ..onDispose(signedIn.dispose);

  final rootNavigator = GlobalKey<NavigatorState>();
  final router = GoRouter(
    navigatorKey: rootNavigator,
    initialLocation: AppRoutes.map,
    refreshListenable: signedIn,
    redirect: (context, state) {
      final atLogin = state.matchedLocation == AppRoutes.login;
      if (!signedIn.value) return atLogin ? null : AppRoutes.login;
      if (atLogin) return AppRoutes.map;
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginPage(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => HomeShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.map,
                builder: (context, state) => const LiveMapPage(),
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
