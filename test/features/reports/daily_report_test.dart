import 'package:fleet_tracker/core/utils/geo.dart';
import 'package:fleet_tracker/features/reports/domain/entities/daily_report.dart';
import 'package:fleet_tracker/features/routes_history/domain/entities/trip.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fixtures.dart';

Trip trip(int startMin, int minutes, double km) => Trip(
  start: t0.add(Duration(minutes: startMin)),
  end: t0.add(Duration(minutes: startMin + minutes)),
  distanceKm: km,
  maxSpeedKmh: 60,
  pointCount: 10,
);

Stop stop(int startMin, int minutes) => Stop(
  start: t0.add(Duration(minutes: startMin)),
  end: t0.add(Duration(minutes: startMin + minutes)),
  location: const GeoPoint(-6.2, 106.8),
);

void main() {
  group('VehicleDayReport', () {
    test('adds up trips and stops', () {
      final report = VehicleDayReport(
        vehicle: truck,
        sampleCount: 120,
        summary: TripSummary(
          trips: [trip(0, 30, 20), trip(45, 30, 25)],
          stops: [stop(30, 15), stop(75, 10)],
        ),
      );
      expect(report.distanceKm, 45);
      expect(report.activeTime, const Duration(hours: 1));
      expect(report.tripCount, 2);
      expect(report.stopCount, 2);
      expect(report.stoppedTime, const Duration(minutes: 25));
      expect(report.averageSpeedKmh, 45);
    });

    test('average speed ignores time spent stopped', () {
      final report = VehicleDayReport(
        vehicle: truck,
        sampleCount: 100,
        summary: TripSummary(trips: [trip(0, 60, 60)], stops: [stop(60, 600)]),
      );
      expect(report.averageSpeedKmh, 60);
    });

    test('a parked vehicle has data but no average speed', () {
      final report = VehicleDayReport(
        vehicle: truck,
        sampleCount: 50,
        summary: TripSummary(trips: const [], stops: [stop(0, 600)]),
      );
      expect(report.hasData, isTrue);
      expect(report.averageSpeedKmh, isNull);
    });

    test('a silent tracker has no data', () {
      const report = VehicleDayReport(
        vehicle: truck,
        sampleCount: 0,
        summary: TripSummary.empty,
      );
      expect(report.hasData, isFalse);
      expect(report.distanceKm, 0);
    });
  });

  group('DailyReport', () {
    test('fleet average weighs vehicles by active time', () {
      final report = DailyReport(
        day: t0,
        vehicles: [
          // 3 h at 60 km/h and 1 h at 20 km/h: 200 km in 4 h.
          VehicleDayReport(
            vehicle: truck,
            sampleCount: 1,
            summary: TripSummary(trips: [trip(0, 180, 180)], stops: const []),
          ),
          VehicleDayReport(
            vehicle: van,
            sampleCount: 1,
            summary: TripSummary(
              trips: [trip(0, 60, 20)],
              stops: [stop(60, 5)],
            ),
          ),
          const VehicleDayReport(
            vehicle: truck,
            sampleCount: 0,
            summary: TripSummary.empty,
          ),
        ],
      );
      expect(report.totalDistanceKm, 200);
      expect(report.totalActiveTime, const Duration(hours: 4));
      expect(report.totalStops, 1);
      expect(report.reportingVehicles, 2);
      expect(report.averageSpeedKmh, 50);
    });

    test('an idle fleet has no average speed', () {
      final report = DailyReport(day: t0, vehicles: const []);
      expect(report.isEmpty, isTrue);
      expect(report.averageSpeedKmh, isNull);
    });
  });
}
