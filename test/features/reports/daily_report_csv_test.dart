import 'package:fleet_tracker/core/utils/geo.dart';
import 'package:fleet_tracker/features/reports/data/daily_report_csv.dart';
import 'package:fleet_tracker/features/reports/domain/entities/daily_report.dart';
import 'package:fleet_tracker/features/routes_history/domain/entities/trip.dart';
import 'package:fleet_tracker/features/vehicles/domain/entities/vehicle.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fixtures.dart';

VehicleDayReport row(
  Vehicle vehicle, {
  TripSummary? summary,
  int samples = 1,
}) => VehicleDayReport(
  vehicle: vehicle,
  summary: summary ?? TripSummary.empty,
  sampleCount: samples,
);

List<String> lines(String csv) => csv.split('\r\n');

void main() {
  final day = DateTime(2026, 3, 2);

  test('writes a header and one row per vehicle, CRLF-terminated', () {
    final csv = DailyReportCsv.encode(
      DailyReport(
        day: day,
        vehicles: [
          row(
            truck,
            samples: 240,
            summary: TripSummary(
              trips: [
                Trip(
                  start: t0,
                  end: t0.add(const Duration(minutes: 90)),
                  distanceKm: 61.234,
                  maxSpeedKmh: 80,
                  pointCount: 180,
                ),
              ],
              stops: [
                Stop(
                  start: t0.add(const Duration(minutes: 90)),
                  end: t0.add(const Duration(minutes: 135)),
                  location: const GeoPoint(-6.2, 106.8),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    expect(csv, endsWith('\r\n'));
    expect(lines(csv), [
      'date,vehicle_id,vehicle_name,plate_number,distance_km,active_minutes,'
          'trips,stops,stopped_minutes,avg_speed_kmh,gps_samples',
      '2026-03-02,V001,Truk 001,B 1234 ABC,61.23,90,1,1,45,40.8,240',
      '',
    ]);
  });

  test('leaves average speed empty for a vehicle that never moved', () {
    final csv = DailyReportCsv.encode(
      DailyReport(day: day, vehicles: [row(van, samples: 0)]),
    );
    expect(lines(csv)[1], '2026-03-02,V002,Van 002,B 5678 DEF,0.00,0,0,0,0,,0');
  });

  test('quotes commas, quotes and line breaks', () {
    const odd = Vehicle(id: 'V3', name: 'Truck "Big", 3', plateNumber: 'B\n3');
    final csv = DailyReportCsv.encode(
      DailyReport(day: day, vehicles: [row(odd)]),
    );
    expect(csv, contains(',"Truck ""Big"", 3","B\n3",'));
  });

  test('defuses names that a spreadsheet would run as a formula', () {
    for (final name in ['=HYPERLINK("x")', '+1', '-1', '@SUM(A1)']) {
      final vehicle = Vehicle(id: 'V9', name: name, plateNumber: 'B 9');
      final csv = DailyReportCsv.encode(
        DailyReport(day: day, vehicles: [row(vehicle)]),
      );
      final field = lines(csv)[1].split(',')[2];
      expect(field, anyOf(startsWith("'"), startsWith('"\'')), reason: name);
    }
  });

  test('an empty fleet is just the header', () {
    final csv = DailyReportCsv.encode(
      DailyReport(day: day, vehicles: const []),
    );
    expect(lines(csv), hasLength(2));
  });
}
