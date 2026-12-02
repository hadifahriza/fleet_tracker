import '../core/utils/geo.dart';

/// Decodes a Google encoded polyline (the format OSRM returns with
/// `geometries=polyline`). [precision] is the number of decimal places the
/// coordinates were rounded to: 5 for OSRM's `polyline`, 6 for `polyline6`.
List<GeoPoint> decodePolyline(String encoded, {int precision = 5}) {
  final factor = _pow10(precision);
  final points = <GeoPoint>[];
  var index = 0;
  var lat = 0;
  var lng = 0;

  int nextValue() {
    var result = 0;
    var shift = 0;
    int byte;
    do {
      if (index >= encoded.length) {
        throw FormatException('Truncated polyline', encoded, index);
      }
      byte = encoded.codeUnitAt(index++) - 63;
      result |= (byte & 0x1f) << shift;
      shift += 5;
    } while (byte >= 0x20);
    return (result & 1) != 0 ? ~(result >> 1) : result >> 1;
  }

  while (index < encoded.length) {
    lat += nextValue();
    lng += nextValue();
    points.add(GeoPoint(lat / factor, lng / factor));
  }
  return points;
}

int _pow10(int n) {
  var result = 1;
  for (var i = 0; i < n; i++) {
    result *= 10;
  }
  return result;
}
