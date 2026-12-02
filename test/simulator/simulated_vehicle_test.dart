import 'dart:math';

import 'package:fleet_tracker/core/utils/geo.dart';
import 'package:fleet_tracker/simulator/road_network.dart';
import 'package:fleet_tracker/simulator/simulated_vehicle.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('driving', () {
    // 10 vehicles, 2 hours of 1 s ticks from 10:00 on a Monday.
    final start = DateTime(2026, 3, 2, 10);
    final traces = <List<(SimMode, double)>>[];
    setUpAll(() {
      for (var i = 0; i < 10; i++) {
        final v = SimulatedVehicle(
          id: 'V${i.toString().padLeft(3, '0')}',
          random: Random(i),
          startedAt: start,
          network: RoadNetwork.jakarta,
          initialMode: SimMode.stopped,
        );
        final trace = <(SimMode, double)>[];
        for (var s = 1; s <= 2 * 3600; s++) {
          v.advance(
            start.add(Duration(seconds: s)),
            const Duration(seconds: 1),
          );
          trace.add((v.mode, v.speedKmh));
        }
        traces.add(trace);
      }
    });

    test('speed ramps up and down instead of jumping', () {
      for (final trace in traces) {
        for (var i = 1; i < trace.length; i++) {
          // Pulling into a stop ends at 0 from a crawl; only check the drive.
          if (trace[i].$1 != SimMode.driving) continue;
          final change = trace[i].$2 - trace[i - 1].$2;
          expect(change, lessThanOrEqualTo(4.3 + 1e-9));
          expect(change, greaterThanOrEqualTo(-9.0 - 1e-9));
        }
      }
    });

    test('vehicles come to a halt mid-trip at red lights', () {
      final halts = traces
          .expand((trace) => trace)
          .where((s) => s.$1 == SimMode.driving && s.$2 == 0)
          .length;
      expect(halts, greaterThan(0));
    });
  });

  test('a parked vehicle reports a few metres of GPS scatter', () {
    final midnight = DateTime(2026, 3, 2);
    final v = SimulatedVehicle(
      id: 'V001',
      random: Random(1),
      startedAt: midnight,
      network: RoadNetwork.jakarta,
      workingDay: true, // parked at the depot until morning
    );
    final errors = <double>[];
    for (var s = 1; s <= 600; s++) {
      final t = midnight.add(Duration(seconds: s));
      final report = v.step(t, const Duration(seconds: 1))!;
      expect(report.speedKmh, 0);
      errors.add(
        haversineKm(GeoPoint(report.lat, report.lng), v.position) * 1000,
      );
    }
    final mean = errors.reduce((a, b) => a + b) / errors.length;
    expect(mean, inInclusiveRange(1, 10));
    expect(errors.reduce(max), lessThan(25));
  });

  group('trafficFactor', () {
    // 2026-03-02 is a Monday.
    double at(int day, int hour, [int minute = 0]) =>
        SimulatedVehicle.trafficFactor(DateTime(2026, 3, day, hour, minute));

    test('rush hours are the slowest part of a weekday', () {
      expect(at(2, 8), lessThan(at(2, 12)));
      expect(at(2, 17, 30), lessThan(at(2, 12)));
      expect(at(2, 12), lessThan(at(2, 23)));
    });

    test('weekends have no rush hour', () {
      expect(at(7, 8), greaterThan(at(2, 8)));
      expect(at(8, 17, 30), greaterThan(at(2, 17, 30)));
    });
  });
}
