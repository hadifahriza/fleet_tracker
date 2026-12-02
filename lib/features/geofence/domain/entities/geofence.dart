import 'dart:math' as math;

import '../../../../core/utils/geo.dart';

/// A named zone on the map (feature F5). Either a [CircleGeofence] or a
/// [PolygonGeofence].
///
/// Containment is computed in a local flat projection around the tested
/// point. At city scale (zones up to tens of kilometres) the error is far
/// below GPS accuracy. Zones crossing the antimeridian or a pole are not
/// supported.
sealed class Geofence {
  const Geofence({required this.id, required this.name});

  final String id;
  final String name;

  /// Whether [point] lies inside the zone, or within [marginMeters] of its
  /// boundary. A positive margin grows the zone outward; it is used to keep a
  /// vehicle "inside" while GPS jitter wobbles it across the edge.
  bool contains(GeoPoint point, {double marginMeters = 0});
}

class CircleGeofence extends Geofence {
  const CircleGeofence({
    required super.id,
    required super.name,
    required this.center,
    required this.radiusMeters,
  }) : assert(radiusMeters > 0, 'radius must be positive');

  final GeoPoint center;
  final double radiusMeters;

  @override
  bool contains(GeoPoint point, {double marginMeters = 0}) =>
      haversineKm(center, point) * 1000 <= radiusMeters + marginMeters;

  @override
  bool operator ==(Object other) =>
      other is CircleGeofence &&
      other.id == id &&
      other.name == name &&
      other.center == center &&
      other.radiusMeters == radiusMeters;

  @override
  int get hashCode => Object.hash(id, name, center, radiusMeters);
}

class PolygonGeofence extends Geofence {
  /// [vertices] are in order (either winding). The ring closes implicitly;
  /// do not repeat the first vertex at the end.
  PolygonGeofence({
    required super.id,
    required super.name,
    required List<GeoPoint> vertices,
  }) : assert(vertices.length >= 3, 'a polygon needs at least 3 vertices'),
       vertices = List.unmodifiable(vertices);

  final List<GeoPoint> vertices;

  @override
  bool contains(GeoPoint point, {double marginMeters = 0}) {
    // Project every vertex to metres east/north of [point], so the point is
    // the origin and edge distances come out in metres.
    final ring = [for (final v in vertices) _toLocalMeters(point, v)];
    if (_originInRing(ring)) return true;
    if (marginMeters <= 0) return false;
    for (var i = 0; i < ring.length; i++) {
      final a = ring[i];
      final b = ring[(i + 1) % ring.length];
      if (_originToSegmentMeters(a, b) <= marginMeters) return true;
    }
    return false;
  }

  @override
  bool operator ==(Object other) =>
      other is PolygonGeofence &&
      other.id == id &&
      other.name == name &&
      _listEquals(other.vertices, vertices);

  @override
  int get hashCode => Object.hash(id, name, Object.hashAll(vertices));
}

const double _metersPerDegree = 111320;

/// Equirectangular projection centred on [origin], in metres (x east, y north).
(double, double) _toLocalMeters(GeoPoint origin, GeoPoint p) {
  final cosLat = math.cos(origin.latitude * math.pi / 180);
  return (
    (p.longitude - origin.longitude) * _metersPerDegree * cosLat,
    (p.latitude - origin.latitude) * _metersPerDegree,
  );
}

/// Ray casting from the origin toward +x. A point exactly on an edge may land
/// either side; the hysteresis margin in the detector absorbs that.
bool _originInRing(List<(double, double)> ring) {
  var inside = false;
  for (var i = 0, j = ring.length - 1; i < ring.length; j = i++) {
    final (xi, yi) = ring[i];
    final (xj, yj) = ring[j];
    if ((yi > 0) != (yj > 0)) {
      final xCross = xi + (0 - yi) * (xj - xi) / (yj - yi);
      if (xCross > 0) inside = !inside;
    }
  }
  return inside;
}

double _originToSegmentMeters((double, double) a, (double, double) b) {
  final (ax, ay) = a;
  final (bx, by) = b;
  final dx = bx - ax;
  final dy = by - ay;
  final lengthSq = dx * dx + dy * dy;
  final t = lengthSq == 0
      ? 0.0
      : ((-ax * dx - ay * dy) / lengthSq).clamp(0.0, 1.0);
  final px = ax + t * dx;
  final py = ay + t * dy;
  return math.sqrt(px * px + py * py);
}

bool _listEquals(List<GeoPoint> a, List<GeoPoint> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
