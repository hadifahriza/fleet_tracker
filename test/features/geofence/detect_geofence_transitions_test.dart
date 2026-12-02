import 'package:fleet_tracker/core/utils/geo.dart';
import 'package:fleet_tracker/features/geofence/domain/entities/geofence.dart';
import 'package:fleet_tracker/features/geofence/domain/entities/geofence_event.dart';
import 'package:fleet_tracker/features/geofence/domain/usecases/detect_geofence_transitions.dart';
import 'package:fleet_tracker/features/tracking/domain/entities/vehicle_position.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fixtures.dart';

const depot = GeoPoint(-6.2, 106.8);
const zone = CircleGeofence(
  id: 'depot',
  name: 'Depot',
  center: depot,
  radiusMeters: 100,
);

/// A sample [meters] north of the depot centre, [minutes] after t0.
VehiclePosition at(double meters, int minutes, {String vehicle = 'V001'}) {
  final p = offsetKm(depot, meters / 1000, 0);
  return pos(
    vehicleId: vehicle,
    lat: p.latitude,
    lng: p.longitude,
    at: t0.add(Duration(minutes: minutes)),
  );
}

List<GeofenceTransition> kinds(GeofenceDetection d) => [
  for (final e in d.events) e.transition,
];

void main() {
  const detect = DetectGeofenceTransitions(hysteresisMeters: 25);

  test('no samples or no zones -> no events', () {
    expect(detect([zone], []).events, isEmpty);
    expect(detect([], [at(0, 0), at(500, 1)]).events, isEmpty);
  });

  test('outside -> inside -> outside fires enter then exit', () {
    final d = detect([zone], [at(500, 0), at(50, 1), at(500, 2)]);

    expect(kinds(d), [GeofenceTransition.enter, GeofenceTransition.exit]);
    expect(d.events.first.at, t0.add(const Duration(minutes: 1)));
    expect(d.events.first.geofenceId, 'depot');
    expect(d.events.first.vehicleId, 'V001');
    expect(d.events.last.at, t0.add(const Duration(minutes: 2)));
  });

  test('first sample only records state, even when inside', () {
    final d = detect([zone], [at(0, 0), at(10, 1)]);
    expect(d.events, isEmpty);
    expect(d.occupancy.isInside('V001', 'depot'), isTrue);
  });

  test('staying inside produces exactly one enter', () {
    final d = detect(
      [zone],
      [at(500, 0), for (var m = 1; m <= 20; m++) at(m.isEven ? 10 : 60, m)],
    );
    expect(kinds(d), [GeofenceTransition.enter]);
  });

  test('jitter across the edge within the hysteresis band does not flap', () {
    // Edge is at 100 m; the band reaches 125 m.
    final d = detect(
      [zone],
      [
        at(500, 0),
        at(95, 1), // enter
        at(110, 2),
        at(98, 3),
        at(120, 4),
        at(99, 5),
        at(124, 6),
      ],
    );
    expect(kinds(d), [GeofenceTransition.enter]);
    expect(d.occupancy.isInside('V001', 'depot'), isTrue);
  });

  test('leaving past the band fires one exit', () {
    final d = detect([zone], [at(500, 0), at(95, 1), at(110, 2), at(130, 3)]);
    expect(kinds(d), [GeofenceTransition.enter, GeofenceTransition.exit]);
    expect(d.events.last.at, t0.add(const Duration(minutes: 3)));
  });

  test('entering needs the strict edge, not the band', () {
    final d = detect([zone], [at(500, 0), at(110, 1), at(120, 2)]);
    expect(d.events, isEmpty);
  });

  test('duplicate and out-of-order samples are ignored', () {
    final d = detect(
      [zone],
      [
        at(500, 0),
        at(50, 2),
        at(50, 2), // duplicate
        at(500, 1), // late delivery
        at(50, 3),
      ],
    );
    expect(kinds(d), [GeofenceTransition.enter]);
  });

  test('vehicles are tracked independently', () {
    final d = detect(
      [zone],
      [
        at(500, 0, vehicle: 'V001'),
        at(50, 0, vehicle: 'V002'),
        at(50, 1, vehicle: 'V001'),
        at(500, 1, vehicle: 'V002'),
      ],
    );
    expect(
      [for (final e in d.events) (e.vehicleId, e.transition)],
      [('V001', GeofenceTransition.enter), ('V002', GeofenceTransition.exit)],
    );
    expect(d.occupancy.zonesOf('V001'), {'depot'});
    expect(d.occupancy.zonesOf('V002'), isEmpty);
  });

  test('overlapping zones each get their own event', () {
    const big = CircleGeofence(
      id: 'city',
      name: 'City',
      center: depot,
      radiusMeters: 1000,
    );
    final d = detect([zone, big], [at(2000, 0), at(500, 1), at(0, 2)]);
    expect([for (final e in d.events) e.geofenceId], ['city', 'depot']);
  });

  test('occupancy carries over between batches (live stream)', () {
    final first = detect([zone], [at(500, 0), at(50, 1)]);
    expect(kinds(first), [GeofenceTransition.enter]);

    final second = detect(
      [zone],
      [at(50, 1), at(60, 2), at(500, 3)],
      previous: first.occupancy,
    );
    // at(50, 1) is a replay of the last sample and must not fire again.
    expect(kinds(second), [GeofenceTransition.exit]);
  });

  test('removed zones are dropped from occupancy', () {
    final first = detect([zone], [at(0, 0)]);
    final second = detect([], [at(0, 1)], previous: first.occupancy);
    expect(second.occupancy.isInside('V001', 'depot'), isNull);
  });

  test('a new zone drawn around a parked vehicle fires nothing', () {
    final before = detect([], [at(0, 0)]);
    final after = detect([zone], [at(0, 1)], previous: before.occupancy);
    expect(after.events, isEmpty);
    expect(after.occupancy.isInside('V001', 'depot'), isTrue);
  });

  test('works with polygon zones', () {
    final square = PolygonGeofence(
      id: 'yard',
      name: 'Yard',
      vertices: [
        offsetKm(offsetKm(depot, 0.1, 0), 0.1, 270),
        offsetKm(offsetKm(depot, 0.1, 0), 0.1, 90),
        offsetKm(offsetKm(depot, 0.1, 180), 0.1, 90),
        offsetKm(offsetKm(depot, 0.1, 180), 0.1, 270),
      ],
    );
    final d = detect(
      [square],
      [
        at(500, 0),
        at(90, 1),
        at(115, 2), // inside the band
        at(140, 3),
      ],
    );
    expect(kinds(d), [GeofenceTransition.enter, GeofenceTransition.exit]);
  });
}
