import 'package:fleet_tracker/core/router/app_gate.dart';
import 'package:fleet_tracker/core/router/app_routes.dart';
import 'package:fleet_tracker/features/auth/auth_providers.dart';
import 'package:fleet_tracker/features/auth/domain/entities/user_session.dart';
import 'package:fleet_tracker/features/driver/domain/entities/driver_shift.dart';
import 'package:fleet_tracker/features/driver/driver_providers.dart';
import 'package:fleet_tracker/features/driver/presentation/controllers/driver_mode_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_driver_repositories.dart';
import '../../helpers/fixtures.dart';

void main() {
  group('redirectFor', () {
    String? go(AppGate gate, String at, {bool driver = false}) =>
        redirectFor(gate, at, driverSignIn: driver);

    test('signed out: only the two sign ins', () {
      expect(go(AppGate.signedOut, AppRoutes.login), isNull);
      expect(go(AppGate.signedOut, AppRoutes.driverLogin), isNull);
      expect(go(AppGate.signedOut, AppRoutes.map), AppRoutes.login);
      expect(go(AppGate.signedOut, AppRoutes.drive), AppRoutes.login);
      // A driver who signed out (or expired) returns to the driver sign in.
      expect(
        go(AppGate.signedOut, AppRoutes.drive, driver: true),
        AppRoutes.driverLogin,
      );
    });

    test('admin: the admin app, never the driver screens', () {
      expect(go(AppGate.admin, AppRoutes.login), AppRoutes.map);
      expect(go(AppGate.admin, AppRoutes.driverLogin), AppRoutes.map);
      expect(go(AppGate.admin, AppRoutes.drive), AppRoutes.map);
      expect(go(AppGate.admin, AppRoutes.driveSettings), AppRoutes.map);
      for (final allowed in [
        AppRoutes.map,
        AppRoutes.history,
        AppRoutes.dailyReport,
        AppRoutes.zones,
        AppRoutes.newZone,
        AppRoutes.assignStops('V001'),
        AppRoutes.settings,
      ]) {
        expect(go(AppGate.admin, allowed), isNull, reason: allowed);
      }
    });

    test('driver without a vehicle: the vehicle step only', () {
      const gate = AppGate.driverChoosingVehicle;
      expect(go(gate, AppRoutes.driverLogin), isNull);
      for (final other in [
        AppRoutes.login,
        AppRoutes.map,
        AppRoutes.history,
        AppRoutes.zones,
        AppRoutes.settings,
        AppRoutes.drive,
      ]) {
        expect(go(gate, other), AppRoutes.driverLogin, reason: other);
      }
    });

    test('driver on shift: the drive screen and its settings only', () {
      const gate = AppGate.driverOnShift;
      expect(go(gate, AppRoutes.drive), isNull);
      expect(go(gate, AppRoutes.driveSettings), isNull);
      for (final other in [
        AppRoutes.login,
        AppRoutes.driverLogin,
        AppRoutes.map,
        AppRoutes.history,
        AppRoutes.dailyReport,
        AppRoutes.assignStops('V001'),
        AppRoutes.zones,
        AppRoutes.settings,
      ]) {
        expect(go(gate, other), AppRoutes.drive, reason: other);
      }
    });

    test('driver restoring: stays on the sign in or the drive screen', () {
      const gate = AppGate.driverRestoring;
      expect(go(gate, AppRoutes.driverLogin), isNull);
      expect(go(gate, AppRoutes.drive), isNull);
      expect(go(gate, AppRoutes.map), AppRoutes.drive);
    });
  });

  group('appGate', () {
    late FakeShifts shifts;
    late FakeItinerary itinerary;
    late FakeDriverLocation gps;

    setUp(() {
      shifts = FakeShifts();
      itinerary = FakeItinerary();
      gps = FakeDriverLocation();
    });

    ProviderContainer container(UserSession? session) => ProviderContainer.test(
      overrides: [
        initialSessionProvider.overrideWithValue(session),
        positionQueueRepositoryProvider.overrideWithValue(FakeQueue()),
        positionUploadRepositoryProvider.overrideWithValue(FakeUpload()),
        driverShiftRepositoryProvider.overrideWithValue(shifts),
        itineraryRepositoryProvider.overrideWithValue(itinerary),
        driverLocationRepositoryProvider.overrideWithValue(gps),
      ],
    );

    test('signed out and admin never start driver mode', () {
      final out = container(null);
      expect(out.read(appGateProvider), AppGate.signedOut);
      expect(out.exists(driverModeProvider), isFalse);

      final admin = container(adminSession);
      expect(admin.read(appGateProvider), AppGate.admin);
      expect(admin.exists(driverModeProvider), isFalse);
    });

    testWidgets('a driver goes to the vehicle step, or to the drive screen '
        'when a shift is saved', (tester) async {
      final choosing = container(driverSession);
      expect(choosing.read(appGateProvider), AppGate.driverRestoring);
      await tester.pump();
      expect(choosing.read(appGateProvider), AppGate.driverChoosingVehicle);
      choosing.dispose();

      shifts.stored = DriverShift(vehicleId: truck.id, startedAt: t0);
      final onShift = container(driverSession);
      onShift.listen(appGateProvider, (_, _) {});
      await tester.pump();
      expect(onShift.read(appGateProvider), AppGate.driverOnShift);
      expect(gps.hasListener, isTrue);
      onShift.dispose();
      expect(gps.hasListener, isFalse);
    });
  });
}
