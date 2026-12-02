import 'package:fleet_tracker/core/utils/geo.dart';
import 'package:fleet_tracker/simulator/fleet_simulator.dart';
import 'package:fleet_tracker/simulator/simulation_area.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final start = DateTime(2026, 3, 2, 9);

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

  test('50 vehicles move inside the city for an hour of ticks', () {
    var now = start;
    final sim = FleetSimulator(vehicleCount: 50, clock: () => now);
    final before = {for (final v in sim.vehicles) v.id: v.position};
    for (var i = 0; i < 3600; i++) {
      now = now.add(const Duration(seconds: 1));
      sim.advance();
    }
    // Straight-line driving towards in-area targets never leaves the area.
    for (final v in sim.vehicles) {
      expect(SimulationArea.jakarta.contains(v.position), isTrue);
    }
    final moved = sim.vehicles
        .where((v) => haversineKm(before[v.id]!, v.position) > 0.5)
        .length;
    expect(moved, greaterThan(25));
  });

  test('history is deterministic per vehicle and day', () async {
    final sim = FleetSimulator(vehicleCount: 5, clock: () => start);
    final from = DateTime(2026, 3, 1);
    final to = from.add(const Duration(hours: 24));
    final a = await sim.fetchRoute('V001', from, to);
    final b = await sim.fetchRoute('V001', from, to);
    final c = await sim.fetchRoute('V002', from, to);
    expect(a, isNotEmpty);
    expect(a, b);
    expect(a, isNot(c));
    // ~one sample per 30 s, minus offline gaps.
    expect(a.length, inInclusiveRange(2000, 2881));
  });

  test('history parks vehicles at night', () async {
    final sim = FleetSimulator(vehicleCount: 1, clock: () => start);
    final from = DateTime(2026, 3, 1, 23);
    final night = await sim.fetchRoute(
      'V001',
      from,
      from.add(const Duration(hours: 4)),
    );
    expect(night.every((s) => s.speedKmh == 0), isTrue);
  });
}
