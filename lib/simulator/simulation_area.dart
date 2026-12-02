import 'dart:math';

import '../core/utils/geo.dart';

/// A lat/lng bounding box vehicles drive inside.
class SimulationArea {
  const SimulationArea({
    required this.south,
    required this.north,
    required this.west,
    required this.east,
  });

  /// Central Jakarta, roughly 22 km x 28 km.
  static const jakarta = SimulationArea(
    south: -6.30,
    north: -6.10,
    west: 106.70,
    east: 106.95,
  );

  final double south;
  final double north;
  final double west;
  final double east;

  GeoPoint randomPoint(Random random) => GeoPoint(
    south + random.nextDouble() * (north - south),
    west + random.nextDouble() * (east - west),
  );

  bool contains(GeoPoint p) =>
      p.latitude >= south &&
      p.latitude <= north &&
      p.longitude >= west &&
      p.longitude <= east;
}
