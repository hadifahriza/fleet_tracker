import 'dart:math' as math;

/// A WGS84 coordinate. Lives in core (pure Dart) because tracking, history and
/// the simulator all speak in coordinates, and the domain must not depend on a
/// map package's `LatLng`.
class GeoPoint {
  const GeoPoint(this.latitude, this.longitude);

  final double latitude;
  final double longitude;

  @override
  bool operator ==(Object other) =>
      other is GeoPoint &&
      other.latitude == latitude &&
      other.longitude == longitude;

  @override
  int get hashCode => Object.hash(latitude, longitude);

  @override
  String toString() => 'GeoPoint($latitude, $longitude)';
}

const double _earthRadiusKm = 6371.0088;

double _rad(double deg) => deg * math.pi / 180;
double _deg(double rad) => rad * 180 / math.pi;

/// Great-circle distance in kilometres. Haversine is accurate to well under
/// 0.5% at city scale, which is more than enough for trip distance.
double haversineKm(GeoPoint a, GeoPoint b) {
  final dLat = _rad(b.latitude - a.latitude);
  final dLng = _rad(b.longitude - a.longitude);
  final h =
      math.pow(math.sin(dLat / 2), 2) +
      math.cos(_rad(a.latitude)) *
          math.cos(_rad(b.latitude)) *
          math.pow(math.sin(dLng / 2), 2);
  return 2 * _earthRadiusKm * math.asin(math.min(1, math.sqrt(h)));
}

/// Initial bearing from [a] to [b], in degrees clockwise from north (0..360).
double bearingDeg(GeoPoint a, GeoPoint b) {
  final lat1 = _rad(a.latitude);
  final lat2 = _rad(b.latitude);
  final dLng = _rad(b.longitude - a.longitude);
  final y = math.sin(dLng) * math.cos(lat2);
  final x =
      math.cos(lat1) * math.sin(lat2) -
      math.sin(lat1) * math.cos(lat2) * math.cos(dLng);
  return (_deg(math.atan2(y, x)) + 360) % 360;
}

/// Moves [from] by [distanceKm] along [bearing]. Uses a flat-earth
/// approximation, which is fine for the sub-kilometre steps the simulator
/// takes.
GeoPoint offsetKm(GeoPoint from, double distanceKm, double bearing) {
  final b = _rad(bearing);
  final dLat = distanceKm * math.cos(b) / 111.32;
  final dLng =
      distanceKm * math.sin(b) / (111.32 * math.cos(_rad(from.latitude)));
  return GeoPoint(from.latitude + dLat, from.longitude + dLng);
}

/// Linear interpolation between two points; [t] in 0..1.
GeoPoint lerpGeo(GeoPoint a, GeoPoint b, double t) => GeoPoint(
  a.latitude + (b.latitude - a.latitude) * t,
  a.longitude + (b.longitude - a.longitude) * t,
);

/// Interpolates headings along the shortest arc (350° -> 10° goes via 0°).
double lerpHeading(double a, double b, double t) {
  final diff = ((b - a + 540) % 360) - 180;
  return (a + diff * t + 360) % 360;
}
