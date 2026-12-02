import 'package:fleet_tracker/features/routes_history/domain/usecases/detect_trips_and_stops.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fixtures.dart';

const min = Duration(minutes: 1);

/// Sample data for F6. Each case is a synthetic, continuous track sampled
/// every 30 s. The expected results are listed in docs/ARCHITECTURE.md.
void main() {
  const detect = DetectTripsAndStops();

  test('empty and single-point tracks have no trips', () {
    expect(detect([]).trips, isEmpty);
    expect(detect([pos()]).trips, isEmpty);
  });

  test('drive 10 min, park 5 min, drive 10 min -> 2 trips, 1 stop', () {
    final result = detect(
      journey([(min * 10, 36), (min * 5, 0), (min * 10, 36)]),
    );

    expect(result.trips, hasLength(2));
    expect(result.stops, hasLength(1));
    expect(result.stops.single.start, t0.add(min * 10));
    expect(result.stops.single.duration, min * 5);
    // 36 km/h for 10 min = 6 km per trip.
    for (final trip in result.trips) {
      expect(trip.distanceKm, closeTo(6, 0.4));
      expect(trip.maxSpeedKmh, 36);
    }
  });

  test('a 1-minute pause (traffic light) does not split the trip', () {
    final result = detect(journey([(min * 5, 30), (min, 0), (min * 5, 30)]));
    expect(result.trips, hasLength(1));
    expect(result.stops, isEmpty);
    expect(result.trips.single.start, t0);
  });

  test('track starting and ending parked -> stop, trip, stop', () {
    final result = detect(
      journey([(min * 10, 0), (min * 10, 40), (min * 10, 1)]),
    );
    expect(result.stops, hasLength(2));
    expect(result.trips, hasLength(1));
    expect(result.stops.first.end, t0.add(min * 10));
    expect(result.trips.single.start, t0.add(min * 10));
    expect(result.trips.single.end, t0.add(min * 20));
  });

  test('a tracker gap longer than 10 min splits trips', () {
    final points = [
      ...journey([(min * 10, 40)]),
      ...journey([(min * 10, 40)], start: t0.add(min * 30)),
    ];
    final result = detect(points);
    expect(result.trips, hasLength(2));
    expect(result.stops, isEmpty);
  });

  test('summary totals add up', () {
    final result = detect(
      journey([(min * 10, 36), (min * 5, 0), (min * 10, 36)]),
    );
    expect(
      result.totalDistanceKm,
      closeTo(result.trips[0].distanceKm + result.trips[1].distanceKm, 1e-9),
    );
    expect(result.trips.first.averageSpeedKmh, closeTo(36, 1.5));
    // First trip runs into the stop (10 min); the last one ends at its final
    // sample, 30 s before the 25-minute mark (9.5 min).
    expect(result.movingTime, min * 19 + const Duration(seconds: 30));
  });
}
