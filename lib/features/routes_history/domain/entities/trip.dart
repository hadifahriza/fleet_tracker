import '../../../../core/utils/geo.dart';

/// A continuous stretch of driving between two stops.
class Trip {
  const Trip({
    required this.start,
    required this.end,
    required this.distanceKm,
    required this.maxSpeedKmh,
    required this.pointCount,
  });

  final DateTime start;
  final DateTime end;
  final double distanceKm;
  final double maxSpeedKmh;
  final int pointCount;

  Duration get duration => end.difference(start);

  /// Distance over wall-clock duration, including short pauses that were too
  /// brief to count as a stop.
  double get averageSpeedKmh {
    final hours = duration.inSeconds / 3600;
    return hours == 0 ? 0 : distanceKm / hours;
  }
}

/// A period where the vehicle stayed below the stationary speed long enough
/// to matter (loading, parking, a break).
class Stop {
  const Stop({required this.start, required this.end, required this.location});

  final DateTime start;
  final DateTime end;
  final GeoPoint location;

  Duration get duration => end.difference(start);
}

/// Output of trip detection, plus the totals the history screen shows.
class TripSummary {
  const TripSummary({required this.trips, required this.stops});

  static const empty = TripSummary(trips: [], stops: []);

  final List<Trip> trips;
  final List<Stop> stops;

  double get totalDistanceKm =>
      trips.fold(0, (sum, trip) => sum + trip.distanceKm);

  Duration get movingTime =>
      trips.fold(Duration.zero, (sum, trip) => sum + trip.duration);
}
