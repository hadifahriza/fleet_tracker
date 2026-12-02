import 'package:fleet_tracker/core/utils/geo.dart';
import 'package:fleet_tracker/features/tracking/data/models/vehicle_position_model.dart';
import 'package:fleet_tracker/simulator/fleet_simulator.dart';
import 'package:fleet_tracker/simulator/road_network.dart';
import 'package:fleet_tracker/simulator/simulated_vehicle.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final start = DateTime(2026, 3, 2, 9);
  final network = RoadNetwork.jakarta;
  final roads = _RoadIndex(network);

  test(
    'creates the requested number of uniquely identified vehicles',
    () async {
      final sim = FleetSimulator(vehicleCount: 50, clock: () => start);
      final vehicles = await sim.fetchVehicles();
      expect(vehicles, hasLength(50));
      expect(vehicles.map((v) => v.id).toSet(), hasLength(50));
    },
  );

  test('first live event is a snapshot of every vehicle', () async {
    final sim = FleetSimulator(vehicleCount: 50, clock: () => start);
    final snapshot = await sim.watchPositions().first;
    expect(snapshot, hasLength(50));
    await sim.dispose();
  });

  test('50 vehicles drive on the roads for an hour of ticks', () {
    var now = start;
    final sim = FleetSimulator(vehicleCount: 50, clock: () => now);
    final before = {for (final v in sim.vehicles) v.id: v.position};
    final reports = <VehiclePositionModel>[];
    for (var i = 0; i < 3600; i++) {
      now = now.add(const Duration(seconds: 1));
      final batch = sim.advance();
      if (i % 60 == 0) reports.addAll(batch);
    }
    for (final r in reports) {
      expect(
        roads.distanceKm(GeoPoint(r.lat, r.lng)),
        lessThan(0.03),
        reason: '${r.vehicleId} at ${r.recordedAt} is off the road',
      );
    }
    final moved = sim.vehicles
        .where((v) => haversineKm(before[v.id]!, v.position) > 0.5)
        .length;
    expect(moved, greaterThan(25));
  });

  group('history', () {
    final sim = FleetSimulator(vehicleCount: 5, clock: () => start);
    final day = DateTime(2026, 3, 2);
    final dayEnd = day.add(const Duration(hours: 24));

    test('is deterministic per vehicle and day', () async {
      final a = await sim.fetchRoute('V001', day, dayEnd);
      final b = await sim.fetchRoute('V001', day, dayEnd);
      final c = await sim.fetchRoute('V002', day, dayEnd);
      expect(a, isNotEmpty);
      expect(a, b);
      expect(a, isNot(c));
      // ~one sample per 30 s (2880), minus offline gaps, plus corner fixes.
      expect(a.length, inInclusiveRange(2000, 4000));
    });

    test('a sub-range matches the same slice of the whole day', () async {
      final whole = await sim.fetchRoute('V003', day, dayEnd);
      final from = day.add(const Duration(hours: 10));
      final to = day.add(const Duration(hours: 12));
      final slice = await sim.fetchRoute('V003', from, to);
      expect(slice, [
        for (final s in whole)
          if (!s.recordedAt.isBefore(from) && !s.recordedAt.isAfter(to)) s,
      ]);
    });

    test('adds fixes at corners between the regular interval', () async {
      final samples = await sim.fetchRoute('V002', day, dayEnd);
      var corners = 0;
      for (var i = 1; i < samples.length; i++) {
        final gap = samples[i].recordedAt.difference(samples[i - 1].recordedAt);
        if (gap < const Duration(seconds: 30) && samples[i].speedKmh > 0) {
          corners++;
        }
      }
      expect(corners, greaterThan(20));
    });

    test('parks vehicles at night', () async {
      final from = DateTime(2026, 3, 1, 23);
      final night = await sim.fetchRoute(
        'V001',
        from,
        from.add(const Duration(hours: 4)),
      );
      expect(night, isNotEmpty);
      expect(night.every((s) => s.speedKmh == 0), isTrue);
    });

    test('a working day starts and ends at the home depot', () async {
      final home = network.homeDepotFor('V004').point;
      final samples = await sim.fetchRoute('V004', day, dayEnd);
      GeoPoint at(int hour) {
        final s = samples.firstWhere((s) => s.recordedAt.hour >= hour);
        return GeoPoint(s.lat, s.lng);
      }

      expect(haversineKm(at(3), home), lessThan(0.05));
      expect(haversineKm(at(23), home), lessThan(0.05));

      var km = 0.0;
      for (var i = 1; i < samples.length; i++) {
        km += haversineKm(
          GeoPoint(samples[i - 1].lat, samples[i - 1].lng),
          GeoPoint(samples[i].lat, samples[i].lng),
        );
      }
      expect(km, inInclusiveRange(30, 300));
    });

    test('moving samples follow the roads', () async {
      final samples = await sim.fetchRoute('V005', day, dayEnd);
      final moving = samples.where((s) => s.speedKmh > 0).toList();
      expect(moving, isNotEmpty);
      for (final s in moving) {
        expect(roads.distanceKm(GeoPoint(s.lat, s.lng)), lessThan(0.03));
      }
    });
  });

  test('live vehicles stop at places and set off again', () {
    var now = start;
    final sim = FleetSimulator(vehicleCount: 20, clock: () => now);
    final seen = <String, Set<SimMode>>{};
    for (var i = 0; i < 2 * 3600; i++) {
      now = now.add(const Duration(seconds: 1));
      sim.advance();
      for (final v in sim.vehicles) {
        (seen[v.id] ??= {}).add(v.mode);
      }
    }
    final both = seen.values.where(
      (modes) => modes.containsAll([SimMode.driving, SimMode.stopped]),
    );
    expect(both.length, greaterThan(10));
  });
}

/// Road geometry resampled every ~10 m into a coarse grid, for "is this
/// point on a road?" checks without scanning every segment.
class _RoadIndex {
  _RoadIndex(RoadNetwork network) {
    for (final place in network.places) {
      for (final road in network.roadsFrom(place.id)) {
        for (var km = 0.0; km <= road.lengthKm; km += 0.01) {
          final p = road.pointAt(km);
          (_cells[_cell(p.latitude, p.longitude)] ??= []).add(p);
        }
      }
    }
  }

  static const _size = 0.002; // ~220 m
  final Map<(int, int), List<GeoPoint>> _cells = {};

  (int, int) _cell(double lat, double lng) =>
      ((lat / _size).floor(), (lng / _size).floor());

  double distanceKm(GeoPoint p) {
    final (row, col) = _cell(p.latitude, p.longitude);
    var best = double.infinity;
    for (var dr = -1; dr <= 1; dr++) {
      for (var dc = -1; dc <= 1; dc++) {
        for (final q in _cells[(row + dr, col + dc)] ?? const <GeoPoint>[]) {
          best = best < haversineKm(p, q) ? best : haversineKm(p, q);
        }
      }
    }
    return best;
  }
}
