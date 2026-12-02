import 'package:fleet_tracker/core/error/failures.dart';
import 'package:fleet_tracker/core/utils/time_range.dart';
import 'package:fleet_tracker/features/reports/domain/usecases/build_daily_report.dart';
import 'package:fleet_tracker/features/routes_history/domain/repositories/route_history_repository.dart';
import 'package:fleet_tracker/features/tracking/domain/entities/vehicle_position.dart';
import 'package:fleet_tracker/features/vehicles/domain/entities/vehicle.dart';
import 'package:fleet_tracker/features/vehicles/domain/repositories/vehicle_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fixtures.dart';

class MockVehicleRepository extends Mock implements VehicleRepository {}

class MockRouteHistoryRepository extends Mock
    implements RouteHistoryRepository {}

const m = Duration(minutes: 1);

void main() {
  late MockVehicleRepository vehicles;
  late MockRouteHistoryRepository routes;
  // t0 is 08:00 on 2 March; "now" is 18:00 the same day.
  final now = t0.add(const Duration(hours: 10));
  final today = DateTime(t0.year, t0.month, t0.day);
  final yesterday = today.subtract(const Duration(days: 1));

  BuildDailyReport build({int concurrency = 6}) => BuildDailyReport(
    vehicles,
    routes,
    clock: () => now,
    concurrency: concurrency,
  );

  void givenFleet(List<Vehicle> fleet) =>
      when(() => vehicles.getVehicles()).thenAnswer((_) async => Right(fleet));

  void givenRoute(String id, List<VehiclePosition> points) => when(
    () => routes.getRoute(id, any()),
  ).thenAnswer((_) async => Right(points));

  setUpAll(() => registerFallbackValue(TimeRange(t0, t0)));
  setUp(() {
    vehicles = MockVehicleRepository();
    routes = MockRouteHistoryRepository();
  });

  test('rejects a day that has not started, before any I/O', () async {
    final r = await build()(today.add(const Duration(days: 1)));
    expect(
      (r.getLeft().toNullable()! as ValidationFailure).issue,
      ValidationIssue.reportDayInFuture,
    );
    verifyZeroInteractions(vehicles);
    verifyZeroInteractions(routes);
  });

  test('reports today up to now and a past day in full', () async {
    givenFleet([truck]);
    givenRoute(truck.id, const []);

    await build()(now);
    await build()(yesterday.add(const Duration(hours: 13)));

    final ranges = verify(
      () => routes.getRoute(truck.id, captureAny()),
    ).captured.cast<TimeRange>();
    expect(ranges, [TimeRange(today, now), TimeRange.day(yesterday)]);
  });

  test('summarises each vehicle with trip detection, sorted by name', () async {
    const alpha = Vehicle(id: 'V009', name: 'alpha', plateNumber: 'B 9');
    givenFleet([van, truck, alpha]);
    // Drive 10 min at 36 km/h, park 5 min, drive 10 min: 2 trips, 1 stop.
    givenRoute(
      truck.id,
      journey([(m * 10, 36), (m * 5, 0), (m * 10, 36)]).reversed.toList(),
    );
    givenRoute(van.id, journey([(m * 30, 0)]));
    givenRoute(alpha.id, const []);

    final report = (await build()(now)).getOrElse((f) => fail('$f'));

    expect(report.day, today);
    expect(
      [for (final v in report.vehicles) v.vehicle.name],
      ['alpha', 'Truk 001', 'Van 002'],
    );

    final [silent, driver, parked] = report.vehicles;
    expect(silent.hasData, isFalse);

    expect(driver.tripCount, 2);
    expect(driver.stopCount, 1);
    expect(driver.distanceKm, closeTo(12, 0.6));
    expect(driver.averageSpeedKmh, closeTo(36, 2));

    expect(parked.hasData, isTrue);
    expect(parked.tripCount, 0);
    expect(parked.averageSpeedKmh, isNull);

    expect(report.reportingVehicles, 2);
    expect(report.totalDistanceKm, driver.distanceKm);
  });

  test('fails when the vehicle list cannot be loaded', () async {
    when(
      () => vehicles.getVehicles(),
    ).thenAnswer((_) async => const Left(NetworkFailure()));
    final r = await build()(now);
    expect(r.getLeft().toNullable(), isA<NetworkFailure>());
    verifyZeroInteractions(routes);
  });

  test('fails as a whole when one vehicle cannot be loaded', () async {
    givenFleet([truck, van]);
    givenRoute(truck.id, journey([(m * 10, 36)]));
    when(
      () => routes.getRoute(van.id, any()),
    ).thenAnswer((_) async => const Left(ServerFailure(500)));

    final r = await build()(now);
    expect(r.getLeft().toNullable(), isA<ServerFailure>());
  });

  test('never has more route requests in flight than allowed', () async {
    final fleet = [
      for (var i = 0; i < 10; i++)
        Vehicle(id: 'V$i', name: 'Vehicle $i', plateNumber: 'B $i'),
    ];
    givenFleet(fleet);
    var inFlight = 0;
    var peak = 0;
    when(() => routes.getRoute(any(), any())).thenAnswer((_) async {
      inFlight++;
      peak = inFlight > peak ? inFlight : peak;
      await Future<void>.delayed(Duration.zero);
      inFlight--;
      return const Right([]);
    });

    final report = (await build(concurrency: 3)(
      now,
    )).getOrElse((f) => fail('$f'));

    expect(report.vehicles, hasLength(10));
    expect(peak, 3);
  });
}
