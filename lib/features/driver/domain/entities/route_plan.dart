import '../../../../core/utils/geo.dart';

/// How to get from the driver's position to the next destination.
class RoutePlan {
  const RoutePlan({
    required this.points,
    required this.distanceMeters,
    required this.duration,
    required this.followsRoads,
  });

  /// From the start to the destination, in order.
  final List<GeoPoint> points;
  final double distanceMeters;

  /// Expected driving time.
  final Duration duration;

  /// False when routing was unavailable and this is a straight line with an
  /// estimated time.
  final bool followsRoads;

  GeoPoint get start => points.first;
}
