import 'package:fleet_tracker/core/utils/geo.dart';
import 'package:fleet_tracker/simulator/road_network.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Road', () {
    // 1 km east, then 1 km north: one right-angle corner at the middle.
    const a = GeoPoint(-6.2, 106.8);
    final b = offsetKm(a, 1, 90);
    final c = offsetKm(b, 1, 0);
    final road = Road(
      from: 0,
      to: 1,
      points: [a, b, c],
      speedLimitsKmh: const [60, 30],
    );

    test('measures length and free-flow time', () {
      expect(road.lengthKm, closeTo(2, 0.01));
      // 1 km at 60 + 1 km at 30 = 1 + 2 minutes.
      expect(road.freeFlowMinutes, closeTo(3, 0.05));
    });

    test('finds points, headings and limits along the way', () {
      expect(
        haversineKm(road.pointAt(0.5), offsetKm(a, 0.5, 90)),
        lessThan(0.005),
      );
      expect(road.headingAt(0.5), closeTo(90, 1));
      expect(road.headingAt(1.5), closeTo(0, 1));
      expect(road.speedLimitAt(0.5), 60);
      expect(road.speedLimitAt(1.5), 30);
      expect(road.pointAt(5), c);
    });

    test('sees the corner and no turn at the ends', () {
      expect(road.turnAt(1), closeTo(90, 2));
      expect(road.turnAt(0), 0);
      expect(road.turnAt(2), 0);
    });
  });

  group('RoadNetwork.jakarta', () {
    final network = RoadNetwork.jakarta;

    test('has depots and enough delivery stops', () {
      expect(network.depots, hasLength(6));
      expect(network.stops.length, greaterThan(40));
    });

    test('every place is reachable from every depot along joined roads', () {
      for (final depot in network.depots) {
        for (final place in network.places) {
          final path = network.path(depot.id, place.id);
          if (place.id == depot.id) {
            expect(path, isEmpty);
            continue;
          }
          expect(path.first.from, depot.id);
          expect(path.last.to, place.id);
          for (var i = 1; i < path.length; i++) {
            expect(path[i].from, path[i - 1].to);
            expect(path[i].points.first, path[i - 1].points.last);
          }
        }
      }
    });

    test('roads start and end exactly on their places', () {
      for (final place in network.places) {
        for (final road in network.roadsFrom(place.id)) {
          expect(road.points.first, place.point);
          expect(road.points.last, network.places[road.to].point);
        }
      }
    });

    test('home depot is stable per vehicle', () {
      final home = network.homeDepotFor('V001');
      expect(home.isDepot, isTrue);
      expect(network.homeDepotFor('V001'), same(home));
      final homes = {
        for (var i = 1; i <= 50; i++)
          network.homeDepotFor('V${i.toString().padLeft(3, '0')}').id,
      };
      expect(homes.length, greaterThan(1));
    });
  });
}
