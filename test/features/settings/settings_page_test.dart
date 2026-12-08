import 'package:fleet_tracker/core/error/failures.dart';
import 'package:fleet_tracker/core/utils/geo.dart';
import 'package:fleet_tracker/features/auth/auth_providers.dart';
import 'package:fleet_tracker/features/settings/presentation/pages/settings_page.dart';
import 'package:fleet_tracker/features/tracking/domain/entities/location_access.dart';
import 'package:fleet_tracker/features/tracking/domain/repositories/device_location_repository.dart';
import 'package:fleet_tracker/features/tracking/tracking_providers.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';

import '../../helpers/fixtures.dart';
import '../../helpers/test_app.dart';

/// Location that takes a while in the system settings, like a real user,
/// and comes back with permission granted.
class _SlowSettingsLocation implements DeviceLocationRepository {
  LocationAccess access = LocationAccess.deniedForever;
  var opened = 0;

  @override
  Future<LocationAccess> checkAccess() async => access;

  @override
  Future<LocationAccess> requestAccess() async => access;

  @override
  Future<Either<Failure, GeoPoint>> currentLocation() async =>
      const Right(GeoPoint(-6.2, 106.8));

  @override
  Future<void> openSystemSettings({required bool permission}) async {
    opened++;
    await Future<void>.delayed(const Duration(seconds: 2));
    access = LocationAccess.granted;
  }
}

void main() {
  // Regression: on the driver's Settings nothing else keeps the location
  // controller alive. It was disposed while the system settings were open,
  // and coming back threw "Cannot use the Ref ... after it has been
  // disposed".
  testWidgets('opening system settings from Settings survives the round '
      'trip and shows the new permission', (tester) async {
    final location = _SlowSettingsLocation();
    await tester.pumpWidget(
      testApp(
        const SettingsPage(),
        overrides: [
          initialSessionProvider.overrideWithValue(driverSession),
          deviceLocationRepositoryProvider.overrideWithValue(location),
        ],
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Blocked — open system settings'), findsOneWidget);

    await tester.tap(find.text('Device location'));
    // Frames pass while the user is in the system settings.
    for (var i = 0; i < 30; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(location.opened, 1);
    expect(find.text('Allowed'), findsOneWidget);
  });
}
