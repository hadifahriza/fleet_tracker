import '../../../routes_history/domain/entities/trip.dart';
import '../../../vehicles/domain/entities/vehicle.dart';

/// One vehicle's day, reduced to the numbers an admin compares (F7).
class VehicleDayReport {
  const VehicleDayReport({
    required this.vehicle,
    required this.summary,
    required this.sampleCount,
  });

  final Vehicle vehicle;
  final TripSummary summary;

  /// GPS samples received that day. Zero means the tracker never reported,
  /// which the UI shows as "no data" rather than as a vehicle that stood
  /// still all day.
  final int sampleCount;

  bool get hasData => sampleCount > 0;

  double get distanceKm => summary.totalDistanceKm;

  /// Time spent in trips. Short pauses inside a trip (traffic lights) count
  /// as active, the same way the replay summary counts them.
  Duration get activeTime => summary.movingTime;

  int get tripCount => summary.trips.length;
  int get stopCount => summary.stops.length;

  Duration get stoppedTime =>
      summary.stops.fold(Duration.zero, (sum, stop) => sum + stop.duration);

  /// Distance over active time, or null for a vehicle that never moved.
  /// Using active time rather than the whole day keeps a truck that drove
  /// one hour at 60 km/h from showing up as 2.5 km/h.
  double? get averageSpeedKmh => _averageSpeed(distanceKm, activeTime);
}

/// The whole fleet for one calendar day.
class DailyReport {
  DailyReport({required this.day, required List<VehicleDayReport> vehicles})
    : vehicles = List.unmodifiable(vehicles);

  /// Local midnight of the reported day.
  final DateTime day;

  /// Sorted by vehicle name.
  final List<VehicleDayReport> vehicles;

  bool get isEmpty => vehicles.isEmpty;

  double get totalDistanceKm =>
      vehicles.fold(0, (sum, v) => sum + v.distanceKm);

  Duration get totalActiveTime =>
      vehicles.fold(Duration.zero, (sum, v) => sum + v.activeTime);

  int get totalStops => vehicles.fold(0, (sum, v) => sum + v.stopCount);

  /// Vehicles that reported at least one sample.
  int get reportingVehicles => vehicles.where((v) => v.hasData).length;

  /// Fleet distance over fleet active time, so busy vehicles weigh more
  /// than ones that drove for five minutes.
  double? get averageSpeedKmh =>
      _averageSpeed(totalDistanceKm, totalActiveTime);
}

double? _averageSpeed(double distanceKm, Duration time) {
  if (time.inSeconds == 0) return null;
  return distanceKm / (time.inSeconds / 3600);
}
