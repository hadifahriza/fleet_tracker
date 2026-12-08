import 'package:fleet_tracker/core/error/failures.dart';
import 'package:fleet_tracker/core/utils/geo.dart';
import 'package:fleet_tracker/features/driver/domain/entities/destination.dart';
import 'package:fleet_tracker/features/driver/domain/entities/route_plan.dart';
import 'package:fleet_tracker/features/driver/domain/usecases/itinerary_usecases.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';

import '../../helpers/fake_driver_repositories.dart';
import '../../helpers/fixtures.dart';

void main() {
  const monas = GeoPoint(-6.175392, 106.827153);
  final north100 = offsetKm(monas, 0.1, 0);
  final north1km = offsetKm(monas, 1, 0);

  Destination stop(
    String id,
    GeoPoint at, {
    DateTime? arrivedAt,
    bool own = false,
  }) => Destination(
    id: id,
    name: id,
    point: at,
    isOwn: own,
    arrivedAt: arrivedAt,
  );

  group('ItineraryRules', () {
    test('next is the first stop not reached yet', () {
      final stops = [
        stop('a', monas, arrivedAt: t0),
        stop('b', north100),
        stop('c', north1km),
      ];
      expect(ItineraryRules.next(stops)?.id, 'b');
      expect(ItineraryRules.next([stop('a', monas, arrivedAt: t0)]), isNull);
      expect(ItineraryRules.next(const []), isNull);
    });

    test('arrival: the closest open stop within 75 m, in any order', () {
      final stops = [
        stop('far', north1km),
        stop('near', offsetKm(monas, 0.05, 0)),
        stop('nearer', offsetKm(monas, 0.02, 90)),
        stop('done', monas, arrivedAt: t0),
      ];
      expect(ItineraryRules.arrivedAt(stops, monas)?.id, 'nearer');
      expect(
        ItineraryRules.arrivedAt(stops, offsetKm(monas, 0.5, 180)),
        isNull,
      );
    });

    group('shouldReroute', () {
      final next = stop('b', north1km);
      final plan = RoutePlan(
        points: [monas, north1km],
        distanceMeters: 1000,
        duration: const Duration(minutes: 3),
        followsRoads: true,
      );

      bool reroute({
        RoutePlan? p,
        String? to = 'b',
        Duration since = const Duration(minutes: 1),
        GeoPoint at = monas,
      }) => ItineraryRules.shouldReroute(
        plan: p,
        plannedTo: to,
        plannedAt: t0,
        next: next,
        position: at,
        now: t0.add(since),
      );

      test('plans when there is no route or the destination changed', () {
        expect(reroute(), isTrue); // no plan yet
        expect(reroute(p: plan, to: 'a'), isTrue);
      });

      test('keeps the route while the driver follows it', () {
        expect(reroute(p: plan, at: offsetKm(monas, 0.1, 0)), isFalse);
      });

      test('plans again after moving away, but not too soon', () {
        final away = offsetKm(monas, 0.4, 90);
        expect(reroute(p: plan, at: away), isTrue);
        expect(
          reroute(p: plan, at: away, since: const Duration(seconds: 10)),
          isFalse,
        );
      });

      test('retries a road route after a straight-line fallback', () {
        final line = PlanRoute.straightLine(monas, north1km);
        expect(reroute(p: line), isTrue);
        expect(reroute(p: line, since: const Duration(seconds: 10)), isFalse);
      });
    });
  });

  group('PlanRoute', () {
    test('uses the road route when routing answers', () async {
      final plan = await PlanRoute(FakeRouting())(monas, north1km);
      expect(plan.followsRoads, isTrue);
      expect(plan.distanceMeters, 2500);
    });

    test('falls back to a straight line when routing fails', () async {
      final routing = FakeRouting()..failure = const NetworkFailure();
      final plan = await PlanRoute(routing)(monas, north1km);
      expect(plan.followsRoads, isFalse);
      expect(plan.points, [monas, north1km]);
      // offsetKm is flat-earth; haversine differs by about 0.1%.
      expect(plan.distanceMeters, closeTo(1000, 5));
      // 1 km at 25 km/h.
      expect(plan.duration, const Duration(seconds: 144));
    });

    test('draws a straight line when no routing server is set', () async {
      final plan = await const PlanRoute(null)(monas, north1km);
      expect(plan.followsRoads, isFalse);
    });
  });

  group('own stops', () {
    test('need a name', () async {
      final repo = FakeItinerary();
      final r = await AddOwnStop(repo)('  ', monas);
      expect(
        (r.getLeft().toNullable()! as ValidationFailure).issue,
        ValidationIssue.emptyStopName,
      );
      expect(repo.stored, isEmpty);
    });

    test('are added trimmed, after the assigned stops', () async {
      final repo = FakeItinerary()
        ..assigned = const [
          AssignedStop(id: 's1', name: 'Gudang', point: monas),
        ];
      await repo.refreshAssigned('V001', t0);
      await AddOwnStop(repo)('  Lunch ', north100);
      final list = (await GetItinerary(repo)()).getOrElse((_) => []);
      expect([for (final d in list) d.name], ['Gudang', 'Lunch']);
      expect(list.last.isOwn, isTrue);
    });

    test('only own stops can be removed', () async {
      final repo = FakeItinerary()
        ..assigned = const [
          AssignedStop(id: 's1', name: 'Gudang', point: monas),
        ];
      final list = (await repo.refreshAssigned(
        'V001',
        t0,
      )).getOrElse((_) => []);
      final r = await RemoveOwnStop(repo)(list.single);
      expect(r.isLeft(), isTrue);
      expect(repo.stored, hasLength(1));
    });
  });

  test('RefreshItinerary asks for the day the shift started', () async {
    DateTime? asked;
    final repo = _DayRecorder((day) => asked = day);
    await RefreshItinerary(repo)('V001', DateTime(2026, 3, 2, 23, 30));
    expect(asked, DateTime(2026, 3, 2));
  });
}

class _DayRecorder extends FakeItinerary {
  _DayRecorder(this.onDay);
  final void Function(DateTime) onDay;

  @override
  Future<Either<Failure, List<Destination>>> refreshAssigned(
    String vehicleId,
    DateTime day,
  ) {
    onDay(day);
    return super.refreshAssigned(vehicleId, day);
  }
}
