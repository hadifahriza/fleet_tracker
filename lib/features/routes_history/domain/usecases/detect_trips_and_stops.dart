import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/geo.dart';
import '../../../tracking/domain/entities/vehicle_position.dart';
import '../entities/trip.dart';

/// Groups raw GPS samples into trips and stops (feature F6).
///
/// Algorithm, in three passes over time-sorted points:
///
/// 1. **Segment**: split the track wherever two consecutive samples are more
///    than [maxGap] apart. A gap means the tracker was off; we do not guess
///    what happened in between.
/// 2. **Classify** each segment into runs of "moving" (speed >=
///    [stationarySpeedKmh]) and "stationary" samples. A stationary run lasts
///    from its first sample until the next moving sample. Runs shorter than
///    [minStopDuration] (traffic lights, jams) are relabelled as moving.
/// 3. **Merge** adjacent moving runs into one [Trip]; each remaining
///    stationary run becomes a [Stop].
///
/// Why speed instead of displacement: speed comes straight from the GPS
/// chip and is far less noisy than the distance between two jittery fixes.
/// Results for the sample data in `test/` are documented in docs/ARCHITECTURE.md.
class DetectTripsAndStops {
  const DetectTripsAndStops({
    this.stationarySpeedKmh = AppConstants.stationarySpeedKmh,
    this.minStopDuration = const Duration(minutes: 3),
    this.maxGap = const Duration(minutes: 10),
  });

  final double stationarySpeedKmh;
  final Duration minStopDuration;
  final Duration maxGap;

  TripSummary call(List<VehiclePosition> points) {
    if (points.length < 2) return TripSummary.empty;
    final trips = <Trip>[];
    final stops = <Stop>[];
    for (final segment in _splitOnGaps(points)) {
      _detectInSegment(segment, trips, stops);
    }
    return TripSummary(trips: trips, stops: stops);
  }

  List<List<VehiclePosition>> _splitOnGaps(List<VehiclePosition> points) {
    final segments = <List<VehiclePosition>>[
      [points.first],
    ];
    for (var i = 1; i < points.length; i++) {
      final gap = points[i].recordedAt.difference(points[i - 1].recordedAt);
      if (gap > maxGap) segments.add([]);
      segments.last.add(points[i]);
    }
    return segments;
  }

  void _detectInSegment(
    List<VehiclePosition> seg,
    List<Trip> trips,
    List<Stop> stops,
  ) {
    // Pass 2: runs of [start, end) indexes with a moving flag.
    final runs = <_Run>[];
    var runStart = 0;
    for (var i = 1; i <= seg.length; i++) {
      final boundary =
          i == seg.length || _isMoving(seg[i]) != _isMoving(seg[runStart]);
      if (boundary) {
        runs.add(_Run(runStart, i, moving: _isMoving(seg[runStart])));
        runStart = i;
      }
    }
    for (final run in runs) {
      if (!run.moving && _runDuration(seg, run) < minStopDuration) {
        run.moving = true;
      }
    }

    // Pass 3: merge consecutive moving runs into trips.
    var tripStart = -1;
    for (var r = 0; r <= runs.length; r++) {
      final run = r < runs.length ? runs[r] : null;
      if (run != null && run.moving) {
        if (tripStart < 0) tripStart = run.start;
        continue;
      }
      if (tripStart >= 0) {
        // Include the first sample of the following stop so the distance
        // covers the final approach.
        final end = run?.start ?? seg.length - 1;
        // A single sample has no duration or distance; it is not a trip.
        if (end > tripStart) trips.add(_buildTrip(seg, tripStart, end));
        tripStart = -1;
      }
      if (run != null) {
        stops.add(
          Stop(
            start: seg[run.start].recordedAt,
            end: _runEndTime(seg, run),
            location: seg[run.start].point,
          ),
        );
      }
    }
  }

  bool _isMoving(VehiclePosition p) => p.speedKmh >= stationarySpeedKmh;

  /// A stationary run ends when the next sample (the first moving one)
  /// arrives, not at its own last sample.
  DateTime _runEndTime(List<VehiclePosition> seg, _Run run) =>
      run.end < seg.length
      ? seg[run.end].recordedAt
      : seg[run.end - 1].recordedAt;

  Duration _runDuration(List<VehiclePosition> seg, _Run run) =>
      _runEndTime(seg, run).difference(seg[run.start].recordedAt);

  Trip _buildTrip(List<VehiclePosition> seg, int from, int to) {
    var distance = 0.0;
    var maxSpeed = 0.0;
    for (var i = from; i <= to; i++) {
      if (i > from) distance += haversineKm(seg[i - 1].point, seg[i].point);
      if (seg[i].speedKmh > maxSpeed) maxSpeed = seg[i].speedKmh;
    }
    return Trip(
      start: seg[from].recordedAt,
      end: seg[to].recordedAt,
      distanceKm: distance,
      maxSpeedKmh: maxSpeed,
      pointCount: to - from + 1,
    );
  }
}

class _Run {
  _Run(this.start, this.end, {required this.moving});
  final int start;
  final int end;
  bool moving;
}
