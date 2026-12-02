import 'package:fleet_tracker/core/utils/geo.dart';
import 'package:fleet_tracker/features/geofence/domain/entities/geofence.dart';
import 'package:flutter_test/flutter_test.dart';

const depot = GeoPoint(-6.2, 106.8);

/// [meters] north (positive) or south of the depot.
GeoPoint north(double meters) => offsetKm(depot, meters / 1000, 0);
GeoPoint east(double meters) => offsetKm(depot, meters / 1000, 90);

void main() {
  group('CircleGeofence', () {
    const zone = CircleGeofence(
      id: 'z1',
      name: 'Depot',
      center: depot,
      radiusMeters: 100,
    );

    test('contains points within the radius', () {
      expect(zone.contains(depot), isTrue);
      expect(zone.contains(north(99)), isTrue);
      expect(zone.contains(east(-99)), isTrue);
    });

    test('excludes points beyond the radius', () {
      expect(zone.contains(north(101)), isFalse);
      expect(zone.contains(east(150)), isFalse);
    });

    test('margin grows the zone outward', () {
      expect(zone.contains(north(120), marginMeters: 25), isTrue);
      expect(zone.contains(north(130), marginMeters: 25), isFalse);
    });
  });

  group('PolygonGeofence', () {
    // A 200 m x 200 m square centred on the depot.
    final square = PolygonGeofence(
      id: 'z2',
      name: 'Yard',
      vertices: [
        offsetKm(north(100), 0.1, 270),
        offsetKm(north(100), 0.1, 90),
        offsetKm(north(-100), 0.1, 90),
        offsetKm(north(-100), 0.1, 270),
      ],
    );

    test('contains points inside, either winding', () {
      final reversed = PolygonGeofence(
        id: 'z2',
        name: 'Yard',
        vertices: square.vertices.reversed.toList(),
      );
      for (final zone in [square, reversed]) {
        expect(zone.contains(depot), isTrue);
        expect(zone.contains(north(90)), isTrue);
        expect(zone.contains(east(-90)), isTrue);
      }
    });

    test('excludes points outside', () {
      expect(square.contains(north(110)), isFalse);
      expect(square.contains(east(300)), isFalse);
    });

    test('handles a concave (L-shaped) polygon', () {
      // L shape: the top-right quadrant of a 200 m square is cut out.
      final l = PolygonGeofence(
        id: 'z3',
        name: 'L',
        vertices: [
          offsetKm(north(100), 0.1, 270),
          north(100),
          depot,
          east(100),
          offsetKm(north(-100), 0.1, 90),
          offsetKm(north(-100), 0.1, 270),
        ],
      );
      final topRight = offsetKm(north(50), 0.05, 90);
      final topLeft = offsetKm(north(50), 0.05, 270);
      expect(l.contains(topRight), isFalse);
      expect(l.contains(topLeft), isTrue);
    });

    test('margin measures distance to the nearest edge', () {
      expect(square.contains(north(120), marginMeters: 25), isTrue);
      expect(square.contains(north(130), marginMeters: 25), isFalse);
      expect(square.contains(east(115), marginMeters: 25), isTrue);
    });

    test('vertices cannot be mutated from outside', () {
      final source = [north(1), east(1), north(-1)];
      final zone = PolygonGeofence(id: 'z', name: 'Z', vertices: source);
      source.add(east(-1));
      expect(zone.vertices, hasLength(3));
      expect(() => zone.vertices.add(depot), throwsUnsupportedError);
    });
  });
}
