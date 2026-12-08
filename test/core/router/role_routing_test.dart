import 'package:drift/native.dart';
import 'package:fleet_tracker/app.dart';
import 'package:fleet_tracker/core/core_providers.dart';
import 'package:fleet_tracker/core/database/app_database.dart';
import 'package:fleet_tracker/features/driver/driver_providers.dart';
import 'package:fleet_tracker/features/settings/domain/entities/app_settings.dart';
import 'package:fleet_tracker/features/settings/settings_providers.dart';
import 'package:fleet_tracker/features/tracking/presentation/controllers/live_fleet_controller.dart';
import 'package:fleet_tracker/features/tracking/tracking_providers.dart';
import 'package:fleet_tracker/features/vehicles/vehicles_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../features/driver/driver_pages_test.dart' show FakeDeviceLocation;
import '../../helpers/fake_driver_repositories.dart';
import '../../helpers/fixtures.dart';
import '../../helpers/test_app.dart';

/// The whole app with its real router: each role reaches only its screens.
void main() {
  late FakeShifts shifts;
  late FakeDriverLocation gps;
  late FakeDeviceLocation device;

  setUp(() {
    shifts = FakeShifts();
    gps = FakeDriverLocation();
    device = FakeDeviceLocation();
  });

  Future<void> pumpApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...baseOverrides(),
          appDatabaseProvider.overrideWithValue(db),
          initialSettingsProvider.overrideWithValue(
            const AppSettings(
              simulatorEnabled: false,
              simulatedVehicleCount: 10,
              themeMode: AppThemeMode.light,
            ),
          ),
          liveFleetProvider.overrideWith((ref) => Stream.value(const [])),
          vehicleListProvider.overrideWith((ref) async => [truck, van]),
          positionQueueRepositoryProvider.overrideWithValue(FakeQueue()),
          positionUploadRepositoryProvider.overrideWithValue(FakeUpload()),
          driverShiftRepositoryProvider.overrideWithValue(shifts),
          driverLocationRepositoryProvider.overrideWithValue(gps),
          deviceLocationRepositoryProvider.overrideWithValue(device),
        ],
        retry: (_, _) => null,
        child: const FleetTrackerApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> signInWithDemo(WidgetTester tester) async {
    await tester.tap(find.byKey(const Key('login-use-demo')));
    await tester.tap(find.byKey(const Key('login-submit')));
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
  }

  testWidgets('an admin gets the four tabs and the fleet settings', (
    tester,
  ) async {
    await pumpApp(tester);
    expect(find.byKey(const Key('login-as-driver')), findsOneWidget);

    await signInWithDemo(tester);
    expect(find.byType(NavigationBar), findsOneWidget);

    await tester.tap(find.text('Settings').last);
    await tester.pumpAndSettle();
    expect(find.text('Vehicle simulator'), findsOneWidget);

    await tester.tap(find.byKey(const Key('settings-sign-out')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('login-as-driver')), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets(
    'a driver picks a vehicle, drives, ends the shift and signs out',
    (tester) async {
      await pumpApp(tester);
      await tester.tap(find.byKey(const Key('login-as-driver')));
      await tester.pumpAndSettle();
      expect(find.text('Driver sign in'), findsOneWidget);

      await signInWithDemo(tester);
      expect(find.text('Hi, Demo Driver'), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);

      await tester.tap(find.byKey(const Key('driver-vehicle')));
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('Van 002').last);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('driver-start')));
      await tester.pumpAndSettle();

      // On shift: the drive screen, no admin tabs.
      expect(find.text('On shift as Van 002'), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);

      // Driver settings: no simulator, sign out ends the shift.
      await tester.tap(find.byTooltip('Settings'));
      await tester.pumpAndSettle();
      expect(find.text('Vehicle simulator'), findsNothing);
      expect(find.text('Also ends your shift'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();

      // Ending the shift goes back to the vehicle step.
      await tester.tap(find.byKey(const Key('driver-end')));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'End shift'));
      await tester.pumpAndSettle();
      expect(shifts.stored, isNull);
      expect(find.text('Hi, Demo Driver'), findsOneWidget);

      // Signing out returns to the driver sign in.
      await tester.tap(find.byKey(const Key('driver-sign-out')));
      await tester.pumpAndSettle();
      expect(find.text('Driver sign in'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    },
  );

  // Regression: the "Open settings" snack bar is shown by the vehicle step,
  // which is gone once the shift starts. Its action used that page's ref
  // and threw "Cannot use ref after the widget was disposed".
  testWidgets('Open settings still works after the shift moved to the drive '
      'screen', (tester) async {
    gps.background = false;
    await pumpApp(tester);
    await tester.tap(find.byKey(const Key('login-as-driver')));
    await tester.pumpAndSettle();
    await signInWithDemo(tester);

    await tester.tap(find.byKey(const Key('driver-vehicle')));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Truk 001').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('driver-start')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    // The drive screen replaced the vehicle step; the snack bar stays.
    expect(find.text('On shift as Truk 001'), findsOneWidget);
    expect(find.byKey(const Key('driver-vehicle')), findsNothing);

    await tester.tap(find.widgetWithText(SnackBarAction, 'Open settings'));
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(device.openedSettings, isTrue);
    await tester.pumpWidget(const SizedBox());
  });
}
