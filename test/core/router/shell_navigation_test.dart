import 'package:fleet_tracker/core/theme/app_theme.dart';
import 'package:fleet_tracker/features/geofence/presentation/pages/geofence_list_page.dart';
import 'package:fleet_tracker/features/tracking/presentation/controllers/live_fleet_controller.dart';
import 'package:fleet_tracker/features/tracking/presentation/pages/live_map_page.dart';
import 'package:fleet_tracker/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../helpers/test_app.dart';

void main() {
  // Tabs in a StatefulShellRoute stay mounted, so every tab's FAB is in the
  // subtree a root-level push animates heroes from. Two FABs with the
  // default hero tag used to throw here.
  testWidgets('pushing the zone editor over the tabs does not clash heroes', (
    tester,
  ) async {
    final root = GlobalKey<NavigatorState>();
    final router = GoRouter(
      navigatorKey: root,
      initialLocation: '/map',
      routes: [
        StatefulShellRoute.indexedStack(
          builder: (context, state, shell) => shell,
          branches: [
            StatefulShellBranch(
              routes: [
                GoRoute(path: '/map', builder: (_, _) => const LiveMapPage()),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/zones',
                  builder: (_, _) => const GeofenceListPage(),
                  routes: [
                    GoRoute(
                      path: 'new',
                      parentNavigatorKey: root,
                      builder: (_, _) => const Scaffold(body: Text('editor')),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...baseOverrides(),
          liveFleetProvider.overrideWith((ref) => Stream.value(const [])),
        ],
        retry: (_, _) => null,
        child: MaterialApp.router(
          routerConfig: router,
          theme: AppTheme.light(),
          locale: const Locale('en'),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    await tester.pump();

    router.go('/zones');
    await tester.pumpAndSettle();
    await tester.tap(find.text('New zone'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('editor'), findsOneWidget);
  });
}
