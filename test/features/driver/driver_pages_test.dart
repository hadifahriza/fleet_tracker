import 'package:fleet_tracker/core/error/failures.dart';
import 'package:fleet_tracker/core/utils/geo.dart';
import 'package:fleet_tracker/features/auth/auth_providers.dart';
import 'package:fleet_tracker/features/auth/domain/entities/user_session.dart';
import 'package:fleet_tracker/features/driver/domain/entities/destination.dart';
import 'package:fleet_tracker/features/driver/domain/entities/device_fix.dart';
import 'package:fleet_tracker/features/driver/domain/entities/driver_shift.dart';
import 'package:fleet_tracker/features/driver/driver_providers.dart';
import 'package:fleet_tracker/features/driver/presentation/pages/drive_page.dart';
import 'package:fleet_tracker/features/driver/presentation/pages/driver_login_page.dart';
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
  late FakeItinerary itinerary;
  late FakeDriverLocation gps;
  late FakeDeviceLocation device;

  setUp(() {
    queue = FakeQueue();
    upload = FakeUpload();
    shifts = FakeShifts();
    itinerary = FakeItinerary();
    gps = FakeDriverLocation();
    device = FakeDeviceLocation();
  });

  Future<void> pump(
    WidgetTester tester,
    Widget page, {
    UserSession? session,
  }) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      testApp(
        page,
        overrides: [
          initialSessionProvider.overrideWithValue(session),
          positionQueueRepositoryProvider.overrideWithValue(queue),
          positionUploadRepositoryProvider.overrideWithValue(upload),
          driverShiftRepositoryProvider.overrideWithValue(shifts),
          itineraryRepositoryProvider.overrideWithValue(itinerary),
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

  Future<void> pickVehicle(WidgetTester tester, String search) async {
    await tester.tap(find.byKey(const Key('driver-vehicle')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('driver-vehicle')), search);
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining(search).last);
    await tester.pumpAndSettle();
  }

  Finder startButton() => find.byKey(const Key('driver-start'));

  group('DriverLoginPage', () {
    testWidgets('signs in a driver, then asks for the vehicle', (tester) async {
      await pump(tester, const DriverLoginPage());
      expect(find.text('Driver sign in'), findsOneWidget);
      expect(find.byKey(const Key('driver-vehicle')), findsNothing);

      await tester.tap(find.byKey(const Key('login-use-demo')));
      await tester.tap(find.byKey(const Key('login-submit')));
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();

      expect(find.text('Hi, Demo Driver'), findsOneWidget);
      expect(find.byKey(const Key('driver-vehicle')), findsOneWidget);
      await unmount(tester);
    });

    testWidgets('refuses an admin account', (tester) async {
      await pump(tester, const DriverLoginPage());
      await tester.enterText(
        find.byKey(const Key('login-email')),
        testConfig.demoEmail,
      );
      await tester.enterText(
        find.byKey(const Key('login-password')),
        testConfig.demoPassword,
      );
      await tester.tap(find.byKey(const Key('login-submit')));
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();

      expect(
        find.text('This is an admin account. Go back to the admin sign in.'),
        findsOneWidget,
      );
      expect(find.byKey(const Key('driver-vehicle')), findsNothing);
      await unmount(tester);
    });

    testWidgets('searches vehicles by plate and starts the shift', (
      tester,
    ) async {
      await pump(tester, const DriverLoginPage(), session: driverSession);
      expect(tester.widget<FilledButton>(startButton()).onPressed, isNull);

      await pickVehicle(tester, 'B 5678');
      await tester.tap(startButton());
      await tester.pumpAndSettle();

      expect(shifts.stored?.vehicleId, van.id);
      expect(gps.hasListener, isTrue);
      await unmount(tester);
    });

    testWidgets('explains background location before asking for it', (
      tester,
    ) async {
      gps.background = false;
      await pump(tester, const DriverLoginPage(), session: driverSession);
      await pickVehicle(tester, 'Truk');
      await tester.tap(startButton());
      await tester.pumpAndSettle();

      expect(find.text('Keep sending in the background?'), findsOneWidget);
      expect(shifts.stored, isNull, reason: 'nothing starts behind the dialog');

      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      // Refused in the OS: the shift still runs, while the app is open.
      expect(shifts.stored?.vehicleId, truck.id);
      expect(find.text('Open settings'), findsOneWidget);
      await unmount(tester);
    });

    testWidgets('dismissing the background dialog starts nothing', (
      tester,
    ) async {
      gps.background = false;
      await pump(tester, const DriverLoginPage(), session: driverSession);
      await pickVehicle(tester, 'Truk');
      await tester.tap(startButton());
      await tester.pumpAndSettle();

      await tester.tapAt(const Offset(5, 5)); // outside the dialog
      await tester.pumpAndSettle();

      expect(shifts.stored, isNull);
      await unmount(tester);
    });

    testWidgets('blocked location stops the start and says how to fix it', (
      tester,
    ) async {
      device.access = LocationAccess.deniedForever;
      await pump(tester, const DriverLoginPage(), session: driverSession);
      await pickVehicle(tester, 'Truk');
      await tester.tap(startButton());
      await tester.pumpAndSettle();

      expect(shifts.stored, isNull);
      await tester.tap(find.text('Open settings'));
      expect(device.openedSettings, isTrue);
      await unmount(tester);
    });
  });

  group('DrivePage destinations', () {
    const origin = GeoPoint(-6.2, 106.8);
    final pasar = offsetKm(origin, 1, 0);
    final gudang = offsetKm(origin, 2, 0);

    setUp(() {
      shifts.stored = DriverShift(vehicleId: truck.id, startedAt: t0);
      itinerary.assigned = [
        AssignedStop(id: 'A', name: 'Pasar Baru', point: pasar),
        AssignedStop(id: 'B', name: 'Gudang Timur', point: gudang),
      ];
    });

    Future<void> fixAt(WidgetTester tester, GeoPoint p) async {
      gps.controller.add(
        Right(
          DeviceFix(
            point: p,
            accuracyMeters: 5,
            recordedAt: DateTime.now(),
            speedKmh: 0,
            headingDeg: 0,
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('lists every destination with its coordinates', (tester) async {
      await pump(tester, const DrivePage(), session: driverSession);

      expect(find.text('Next: Pasar Baru'), findsOneWidget);
      expect(find.text('Destinations · 0 of 2 done'), findsOneWidget);
      expect(find.text('Gudang Timur'), findsOneWidget);
      expect(
        find.textContaining(
          '${gudang.latitude.toStringAsFixed(6)}, '
          '${gudang.longitude.toStringAsFixed(6)}',
        ),
        findsOneWidget,
      );
      expect(find.text('Waiting for GPS to plan the route.'), findsOneWidget);
      await unmount(tester);
    });

    testWidgets('shows the route to the next stop once there is a fix', (
      tester,
    ) async {
      await pump(tester, const DrivePage(), session: driverSession);
      await fixAt(tester, origin);

      // No routing server in tests: a straight line with an estimate.
      expect(find.textContaining('in a straight line'), findsOneWidget);
      expect(find.byKey(const Key('driver-position')), findsOneWidget);
      await unmount(tester);
    });

    testWidgets('Arrived moves on to the next destination', (tester) async {
      await pump(tester, const DrivePage(), session: driverSession);

      await tester.tap(find.byKey(const Key('driver-arrived')));
      await tester.pumpAndSettle();

      expect(find.text('Next: Gudang Timur'), findsOneWidget);
      expect(find.text('Destinations · 1 of 2 done'), findsOneWidget);
      expect(find.textContaining('Arrived at'), findsOneWidget);
      await unmount(tester);
    });

    testWidgets('the driver adds a stop of their own, then removes it', (
      tester,
    ) async {
      await pump(tester, const DrivePage(), session: driverSession);

      await tester.ensureVisible(find.byKey(const Key('driver-add-stop')));
      await tester.tap(find.byKey(const Key('driver-add-stop')));
      await tester.pumpAndSettle();
      expect(find.text('Add a stop'), findsOneWidget);

      await tester.tap(find.byKey(const Key('stop-save')));
      await tester.pumpAndSettle();
      expect(find.text('Give the stop a name.'), findsOneWidget);

      await tester.enterText(find.byKey(const Key('stop-name')), 'Lunch');
      await tester.tap(find.byKey(const Key('stop-save')));
      await tester.pumpAndSettle();

      expect(find.text('Add a stop'), findsNothing);
      expect(find.text('Lunch'), findsOneWidget);
      expect(find.textContaining('Your stop'), findsOneWidget);
      expect(itinerary.stored.last.isOwn, isTrue);

      await tester.ensureVisible(find.byTooltip('Remove stop'));
      await tester.tap(find.byTooltip('Remove stop'));
      await tester.pumpAndSettle();
      expect(find.text('Lunch'), findsNothing);
      await unmount(tester);
    });

    testWidgets('says when there is nothing to visit', (tester) async {
      itinerary.assigned = const [];
      await pump(tester, const DrivePage(), session: driverSession);
      expect(
        find.text(
          'No destinations for this shift yet. Add your own with Add stop.',
        ),
        findsOneWidget,
      );
      await unmount(tester);
    });
  });

  group('DrivePage', () {
    testWidgets('shows the vehicle, the queue and upload problems', (
      tester,
    ) async {
      shifts.stored = DriverShift(vehicleId: truck.id, startedAt: t0);
      await queue.enqueue(pos());
      await queue.enqueue(pos(at: t0.add(const Duration(seconds: 30))));
      upload.respond = (_, _) => const Left(NetworkFailure());
      await pump(tester, const DrivePage(), session: driverSession);

      expect(find.text('On shift as Truk 001'), findsOneWidget);
      expect(find.text('B 1234 ABC'), findsOneWidget);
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

    testWidgets('says when it only sends while the app is open', (
      tester,
    ) async {
      gps.background = false;
      shifts.stored = DriverShift(vehicleId: truck.id, startedAt: t0);
      await pump(tester, const DrivePage(), session: driverSession);

      expect(find.text('Sending only while the app is open'), findsOneWidget);
      await unmount(tester);
    });

    testWidgets('End shift asks first, then stops sending', (tester) async {
      shifts.stored = DriverShift(vehicleId: truck.id, startedAt: t0);
      await pump(tester, const DrivePage(), session: driverSession);

      await tester.tap(find.byKey(const Key('driver-end')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(shifts.stored, isNotNull);

      await tester.tap(find.byKey(const Key('driver-end')));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'End shift'));
      // The page now waits for the router to move on (a spinner), so no
      // pumpAndSettle.
      await tester.pump(const Duration(milliseconds: 500));

      expect(shifts.stored, isNull);
      expect(gps.hasListener, isFalse);
      await unmount(tester);
    });
  });
}
