import 'package:drift/native.dart';
import 'package:fleet_tracker/app.dart';
import 'package:fleet_tracker/core/core_providers.dart';
import 'package:fleet_tracker/core/database/app_database.dart';
import 'package:fleet_tracker/features/settings/domain/entities/app_settings.dart';
import 'package:fleet_tracker/features/settings/settings_providers.dart';
import 'package:fleet_tracker/features/tracking/presentation/widgets/fleet_status_bar.dart';
import 'package:fleet_tracker/features/tracking/presentation/widgets/vehicle_marker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import '../test/helpers/test_app.dart';

/// Main flow: login -> live map with simulated vehicles.
///
/// Run on a device or desktop:
///   `flutter test integration_test -d windows` (or an emulator id)
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('demo login leads to the live map', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...baseOverrides(),
          appDatabaseProvider.overrideWithValue(
            AppDatabase(NativeDatabase.memory()),
          ),
          initialSettingsProvider.overrideWithValue(
            const AppSettings(
              simulatorEnabled: true,
              simulatedVehicleCount: 20,
              themeMode: AppThemeMode.light,
            ),
          ),
        ],
        retry: (_, _) => null,
        child: const FleetTrackerApp(),
      ),
    );
    await tester.pumpAndSettle();

    // Unauthenticated users land on login.
    expect(find.byKey(const Key('login-submit')), findsOneWidget);

    await tester.tap(find.byKey(const Key('login-use-demo')));
    await tester.tap(find.byKey(const Key('login-submit')));

    // Demo login (~400 ms) + simulator registry (~300 ms) + first tick.
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }

    expect(find.byType(FleetStatusBar), findsOneWidget);
    expect(find.byType(VehicleMarker), findsWidgets);
    expect(find.byType(NavigationBar), findsOneWidget);
  });
}
