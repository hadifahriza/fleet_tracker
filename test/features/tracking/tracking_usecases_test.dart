import 'dart:async';

import 'package:fleet_tracker/core/error/failures.dart';
import 'package:fleet_tracker/core/utils/geo.dart';
import 'package:fleet_tracker/features/tracking/domain/entities/live_vehicle.dart';
import 'package:fleet_tracker/features/tracking/domain/entities/location_access.dart';
import 'package:fleet_tracker/features/tracking/domain/entities/vehicle_position.dart';
import 'package:fleet_tracker/features/tracking/domain/repositories/device_location_repository.dart';
import 'package:fleet_tracker/features/tracking/domain/repositories/tracking_repository.dart';
import 'package:fleet_tracker/features/tracking/domain/usecases/device_location.dart';
import 'package:fleet_tracker/features/tracking/domain/usecases/resolve_vehicle_status.dart';
import 'package:fleet_tracker/features/tracking/domain/usecases/watch_live_fleet.dart';
import 'package:fleet_tracker/features/vehicles/domain/entities/vehicle.dart';
import 'package:fleet_tracker/features/vehicles/domain/repositories/vehicle_repository.dart';
import 'package:fleet_tracker/features/vehicles/domain/usecases/get_vehicles.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fixtures.dart';

class MockVehicleRepository extends Mock implements VehicleRepository {}

class MockTrackingRepository extends Mock implements TrackingRepository {}

class MockDeviceLocationRepository extends Mock
    implements DeviceLocationRepository {}

void main() {
  group('ResolveVehicleStatus', () {
    const resolve = ResolveVehicleStatus();

    test('moving at or above 3 km/h', () {
      expect(resolve(pos(speed: 3), t0), VehicleStatus.moving);
      expect(resolve(pos(speed: 50), t0), VehicleStatus.moving);
    });

    test('idle below 3 km/h (GPS jitter on a parked vehicle)', () {
      expect(resolve(pos(speed: 2.9), t0), VehicleStatus.idle);
    });

    test('offline after 5 minutes of silence, even if last speed was high', () {
      final now = t0.add(const Duration(minutes: 5, seconds: 1));
      expect(resolve(pos(speed: 60), now), VehicleStatus.offline);
    });

    test('exactly 5 minutes is still online', () {
      final now = t0.add(const Duration(minutes: 5));
      expect(resolve(pos(speed: 60), now), VehicleStatus.moving);
    });
  });

  group('WatchLiveFleet', () {
    late MockVehicleRepository vehicles;
    late MockTrackingRepository tracking;
    late StreamController<Either<Failure, List<VehiclePosition>>> positions;

    setUp(() {
      vehicles = MockVehicleRepository();
      tracking = MockTrackingRepository();
      positions = StreamController();
      when(() => tracking.watchPositions()).thenAnswer((_) => positions.stream);
    });

    WatchLiveFleet build({DateTime? now}) => WatchLiveFleet(
      getVehicles: GetVehicles(vehicles),
      tracking: tracking,
      clock: () => now ?? t0,
    );

    test('joins registry with latest positions and derives status', () async {
      when(
        () => vehicles.getVehicles(),
      ).thenAnswer((_) async => const Right([truck, van]));
      final events = build().call();
      final expectation = expectLater(
        events,
        emitsInOrder([
          isA<Right<Failure, List<LiveVehicle>>>().having(
            (e) => e.value.map((v) => (v.id, v.status)).toList(),
            'fleet',
            [('V001', VehicleStatus.moving)],
          ),
          isA<Right<Failure, List<LiveVehicle>>>().having(
            (e) => e.value.map((v) => (v.id, v.status)).toList(),
            'fleet',
            [('V001', VehicleStatus.idle), ('V002', VehicleStatus.moving)],
          ),
        ]),
      );
      positions
        ..add(Right([pos(speed: 40)]))
        ..add(Right([pos(speed: 0), pos(vehicleId: 'V002', speed: 20)]));
      await expectation;
    });

    test('ignores out-of-order samples', () async {
      when(
        () => vehicles.getVehicles(),
      ).thenAnswer((_) async => const Right([truck]));
      final first = build().call().skip(1).first;
      positions
        ..add(Right([pos(lat: 1, at: t0)]))
        ..add(
          Right([pos(lat: 2, at: t0.subtract(const Duration(seconds: 10)))]),
        );
      final event = await first;
      expect(event.getRight().toNullable()!.single.position.point.latitude, 1);
    });

    test('emits the registry failure and stops', () async {
      when(
        () => vehicles.getVehicles(),
      ).thenAnswer((_) async => const Left(NetworkFailure()));
      final events = await build().call().toList();
      expect(events, hasLength(1));
      expect(events.single.getLeft().toNullable(), isA<NetworkFailure>());
      verifyNever(() => tracking.watchPositions());
    });

    test('forwards stream failures', () async {
      when(
        () => vehicles.getVehicles(),
      ).thenAnswer((_) async => const Right([truck]));
      final first = build().call().first;
      positions.add(const Left(RealtimeNotConfiguredFailure()));
      expect(
        (await first).getLeft().toNullable(),
        isA<RealtimeNotConfiguredFailure>(),
      );
    });
  });

  group('Device location use cases', () {
    late MockDeviceLocationRepository repo;
    setUp(() => repo = MockDeviceLocationRepository());

    test('CheckLocationAccess does not prompt', () async {
      when(
        () => repo.checkAccess(),
      ).thenAnswer((_) async => LocationAccess.notDetermined);
      expect(await CheckLocationAccess(repo)(), LocationAccess.notDetermined);
      verifyNever(() => repo.requestAccess());
    });

    test('RequestLocationAccess prompts', () async {
      when(
        () => repo.requestAccess(),
      ).thenAnswer((_) async => LocationAccess.granted);
      expect(await RequestLocationAccess(repo)(), LocationAccess.granted);
    });

    test('GetDeviceLocation returns the position when granted', () async {
      when(
        () => repo.checkAccess(),
      ).thenAnswer((_) async => LocationAccess.granted);
      when(
        () => repo.currentLocation(),
      ).thenAnswer((_) async => const Right(GeoPoint(1, 2)));
      final r = await GetDeviceLocation(repo)();
      expect(r.getRight().toNullable(), const GeoPoint(1, 2));
    });

    for (final (access, matcher) in [
      (LocationAccess.serviceDisabled, isA<LocationServiceDisabledFailure>()),
      (
        LocationAccess.deniedForever,
        isA<LocationPermissionFailure>().having(
          (f) => f.permanent,
          'permanent',
          true,
        ),
      ),
      (
        LocationAccess.notDetermined,
        isA<LocationPermissionFailure>().having(
          (f) => f.permanent,
          'permanent',
          false,
        ),
      ),
    ]) {
      test('GetDeviceLocation maps $access to a failure', () async {
        when(() => repo.checkAccess()).thenAnswer((_) async => access);
        final r = await GetDeviceLocation(repo)();
        expect(r.getLeft().toNullable(), matcher);
        verifyNever(() => repo.currentLocation());
      });
    }

    test('OpenLocationSettings picks the right screen', () async {
      when(
        () => repo.openSystemSettings(permission: any(named: 'permission')),
      ).thenAnswer((_) async {});
      await OpenLocationSettings(repo)(const LocationServiceDisabledFailure());
      verify(() => repo.openSystemSettings(permission: false)).called(1);
      await OpenLocationSettings(repo)(
        const LocationPermissionFailure(permanent: true),
      );
      verify(() => repo.openSystemSettings(permission: true)).called(1);
    });
  });
}
