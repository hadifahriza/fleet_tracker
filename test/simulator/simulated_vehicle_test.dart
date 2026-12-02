import 'package:fleet_tracker/simulator/simulated_vehicle.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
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
