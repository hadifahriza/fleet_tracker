import 'package:fleet_tracker/core/error/failures.dart';
import 'package:fleet_tracker/core/utils/geo.dart';
import 'package:fleet_tracker/features/driver/domain/entities/driver_shift.dart';
import 'package:fleet_tracker/features/driver/driver_providers.dart';
import 'package:fleet_tracker/features/driver/presentation/widgets/driver_mode_section.dart';
import 'package:fleet_tracker/features/tracking/domain/entities/location_access.dart';
import 'package:fleet_tracker/features/tracking/domain/repositories/device_location_repository.dart';
import 'package:fleet_tracker/features/tracking/tracking_providers.dart';
import 'package:fleet_tracker/features/vehicles/vehicles_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';

import '../../helpers/fake_driver_repositories.dart';
import '../../helpers/fixtures.dart';
import '../../helpers/test_app.dart';

class FakeDeviceLocation implements DeviceLocationRepository {
  LocationAccess access = LocationAccess.granted;
  bool openedSettings = false;

  @override
  Future<LocationAccess> checkAccess() async => access;

  @override
  Future<LocationAccess> requestAccess() async => access;

  @override
  Future<Either<Failure, GeoPoint>> currentLocation() async =>
      const Right(GeoPoint(-6.2, 106.8));

  @override
  Future<void> openSystemSettings({required bool permission}) async =>
      openedSettings = true;
}

void main() {
  late FakeQueue queue;
  late FakeUpload upload;
  late FakeShifts shifts;
  late FakeDriverLocation gps;
  late FakeDeviceLocation device;

  setUp(() {
    queue = FakeQueue();
    upload = FakeUpload();
    shifts = FakeShifts();
    gps = FakeDriverLocation();
    device = FakeDeviceLocation();
  });

  Future<void> pumpSection(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      testApp(
        const Scaffold(body: SingleChildScrollView(child: DriverModeSection())),
        overrides: [
          positionQueueRepositoryProvider.overrideWithValue(queue),
          positionUploadRepositoryProvider.overrideWithValue(upload),
          driverShiftRepositoryProvider.overrideWithValue(shifts),
          driverLocationRepositoryProvider.overrideWithValue(gps),
          deviceLocationRepositoryProvider.overrideWithValue(device),
          vehicleListProvider.overrideWith((ref) async => [truck, van]),
        ],
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Unmounting disposes the providers, which cancels the upload timer.
  Future<void> unmount(WidgetTester tester) =>
      tester.pumpWidget(const SizedBox());

  Future<void> pickVehicle(WidgetTester tester, String name) async {
    await tester.tap(find.byType(DropdownMenu<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text(name).last);
    await tester.pumpAndSettle();
  }

  Finder startButton() => find.widgetWithText(FilledButton, 'Start shift');

  testWidgets('starts a shift once a vehicle is picked', (tester) async {
    await pumpSection(tester);
    expect(
      find.text("Send this phone's location as one of the fleet's vehicles."),
      findsOneWidget,
    );
    expect(tester.widget<FilledButton>(startButton()).onPressed, isNull);

    await pickVehicle(tester, 'Van 002');
    await tester.tap(startButton());
    await tester.pumpAndSettle();

    expect(shifts.stored?.vehicleId, van.id);
    expect(gps.hasListener, isTrue);
    expect(find.text('On shift as Van 002'), findsOneWidget);
    expect(find.text('Everything sent'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('explains background location before asking for it', (
    tester,
  ) async {
    gps.background = false;
    await pumpSection(tester);
    await pickVehicle(tester, 'Truk 001');
    await tester.tap(startButton());
    await tester.pumpAndSettle();

    expect(find.text('Keep sending in the background?'), findsOneWidget);
    expect(shifts.stored, isNull, reason: 'nothing starts behind the dialog');

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    // Refused in the OS: the shift still runs, while the app is open.
    expect(shifts.stored?.vehicleId, truck.id);
    expect(find.text('Sending only while the app is open'), findsOneWidget);
    expect(find.text('Open settings'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('dismissing the background dialog starts nothing', (
    tester,
  ) async {
    gps.background = false;
    await pumpSection(tester);
    await pickVehicle(tester, 'Truk 001');
    await tester.tap(startButton());
    await tester.pumpAndSettle();

    await tester.tapAt(const Offset(5, 5)); // outside the dialog
    await tester.pumpAndSettle();

    expect(shifts.stored, isNull);
    expect(startButton(), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('blocked location stops the start and says how to fix it', (
    tester,
  ) async {
    device.access = LocationAccess.deniedForever;
    await pumpSection(tester);
    await pickVehicle(tester, 'Truk 001');
    await tester.tap(startButton());
    await tester.pumpAndSettle();

    expect(shifts.stored, isNull);
    expect(
      find.text('Location permission is blocked. Allow it in system settings.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Open settings'));
    expect(device.openedSettings, isTrue);
    await unmount(tester);
  });

  testWidgets('shows the queue and upload problems, and sends on request', (
    tester,
  ) async {
    shifts.stored = DriverShift(vehicleId: truck.id, startedAt: t0);
    await queue.enqueue(pos());
    await queue.enqueue(pos(at: t0.add(const Duration(seconds: 30))));
    upload.respond = (_, _) => const Left(NetworkFailure());
    await pumpSection(tester);

    expect(find.text('On shift as Truk 001'), findsOneWidget);
    expect(find.text('Since 08:00'), findsOneWidget);
    expect(find.text('2 locations waiting to upload'), findsOneWidget);
    expect(
      find.text("Can't reach the server. Check your connection."),
      findsOneWidget,
    );
    expect(find.text('Will try again automatically.'), findsOneWidget);

    upload.respond = null;
    await tester.tap(find.text('Send now'));
    await tester.pumpAndSettle();

    expect(find.text('Everything sent'), findsOneWidget);
    expect(find.text('Will try again automatically.'), findsNothing);
    expect(find.textContaining('Last sent at'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('ending the shift returns to the start form', (tester) async {
    shifts.stored = DriverShift(vehicleId: truck.id, startedAt: t0);
    await pumpSection(tester);

    await tester.tap(find.text('End shift'));
    await tester.pumpAndSettle();

    expect(shifts.stored, isNull);
    expect(gps.hasListener, isFalse);
    expect(startButton(), findsOneWidget);
    await unmount(tester);
  });
}
