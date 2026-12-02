import '../../../tracking/domain/entities/vehicle_position.dart';
import 'trip.dart';

/// Everything the history screen needs for one vehicle and time range.
class RouteHistory {
  const RouteHistory({required this.points, required this.summary});

  /// Sorted by `recordedAt`, oldest first.
  final List<VehiclePosition> points;
  final TripSummary summary;

  bool get isEmpty => points.isEmpty;
}
