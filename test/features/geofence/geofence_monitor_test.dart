import 'dart:async';

import 'package:fleet_tracker/core/utils/geo.dart';
import 'package:fleet_tracker/features/geofence/domain/entities/geofence.dart';
import 'package:fleet_tracker/features/geofence/domain/entities/geofence_event.dart';
import 'package:fleet_tracker/features/geofence/geofence_providers.dart';
import 'package:fleet_tracker/features/geofence/presentation/controllers/geofence_monitor.dart';
import 'package:fleet_tracker/features/tracking/domain/entities/live_vehicle.dart';
import 'package:fleet_tracker/features/tracking/presentation/controllers/live_fleet_controller.dart';
import 'package:fleet_tracker/features/vehicles/domain/entities/vehicle.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_geofence_repository.dart';
import '../../helpers/fixtures.dart';

const depot = GeoPoint(-6.2, 106.8);
const zone = CircleGeofence(
  id: 'depot',
  name: 'Depot',
  center: depot,
  radiusMeters: 100,
);

/// The fleet with [truck] [meters] north of the depot, [minutes] after t0.
List<LiveVehicle> fleetAt(double meters, int minutes) {
  final p = offsetKm(depot, meters / 1000, 0);
  return [
    LiveVehicle(
      vehicle: truck,
      position: pos(
        lat: p.latitude,
        lng: p.longitude,
        at: t0.add(Duration(minutes: minutes)),
      ),
      status: VehicleStatus.idle,
    ),
  ];
}

void main() {
  late StreamController<List<LiveVehicle>> fleet;
  late FakeGeofenceRepository repo;
  late ProviderContainer container;
  late List<List<GeofenceEvent>> announced;

  setUp(() {
    fleet = StreamController();
    repo = FakeGeofenceRepository([zone]);
    container = ProviderContainer.test(
      overrides: [
        liveFleetProvider.overrideWith((ref) => fleet.stream),
        geofenceRepositoryProvider.overrideWithValue(repo),
      ],
    );
    announced = [];
    container.listen(
      geofenceMonitorProvider,
      (_, events) => announced.add(events),
    );
  });
  tearDown(() => fleet.close());

  Future<void> send(List<LiveVehicle> snapshot) async {
    fleet.add(snapshot);
    // Stream delivery, detection and the async event write.
    for (var i = 0; i < 5; i++) {
      await Future<void>.delayed(Duration.zero);
    }
  }

  test('entering and leaving a zone is announced and stored', () async {
    await send(fleetAt(500, 0));
    await send(fleetAt(20, 1));
    await send(fleetAt(20, 2)); // still inside: nothing new
    await send(fleetAt(500, 3));

    expect(
      [for (final batch in announced) batch.single.transition],
      [GeofenceTransition.enter, GeofenceTransition.exit],
    );
    expect(repo.events, hasLength(2));
    expect(repo.events.first.vehicleId, truck.id);
    expect(repo.events.first.geofenceId, 'depot');
  });

  test('a vehicle first seen inside a zone is not announced', () async {
    await send(fleetAt(0, 0));
    await send(fleetAt(10, 1));
    expect(announced, isEmpty);
    expect(repo.events, isEmpty);
  });

  test('a zone added later starts tracking without a false enter', () async {
    await repo.deleteGeofence('depot');
    await send(fleetAt(0, 0));
    await repo.saveGeofence(zone);
    await send(fleetAt(0, 1));
    await send(fleetAt(500, 2));

    expect(
      [for (final batch in announced) batch.single.transition],
      [GeofenceTransition.exit],
    );
  });
}
