import 'package:fleet_tracker/core/utils/geo.dart';
import 'package:fleet_tracker/simulator/polyline.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('decodes the reference example from the polyline spec', () {
    expect(decodePolyline(r'_p~iF~ps|U_ulLnnqC_mqNvxq`@'), const [
      GeoPoint(38.5, -120.2),
      GeoPoint(40.7, -120.95),
      GeoPoint(43.252, -126.453),
    ]);
  });

  test('honours precision 6', () {
    // Same coordinates encoded at 1e-5 read 10x smaller at 1e-6.
    final points = decodePolyline(r'_p~iF~ps|U', precision: 6);
    expect(points.single.latitude, closeTo(3.85, 1e-9));
    expect(points.single.longitude, closeTo(-12.02, 1e-9));
  });

  test('empty string is an empty line', () {
    expect(decodePolyline(''), isEmpty);
  });

  test('rejects a truncated polyline', () {
    expect(() => decodePolyline('_p~iF~ps'), throwsFormatException);
  });
}
