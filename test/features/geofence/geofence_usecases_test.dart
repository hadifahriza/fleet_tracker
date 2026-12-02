import 'package:fleet_tracker/core/error/failures.dart';
import 'package:fleet_tracker/core/utils/geo.dart';
import 'package:fleet_tracker/core/utils/time_range.dart';
import 'package:fleet_tracker/features/geofence/domain/entities/geofence.dart';
import 'package:fleet_tracker/features/geofence/domain/repositories/geofence_repository.dart';
import 'package:fleet_tracker/features/geofence/domain/usecases/geofence_usecases.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fixtures.dart';

class MockGeofenceRepository extends Mock implements GeofenceRepository {}

const depot = GeoPoint(-6.2, 106.8);

CircleGeofence circle({String name = 'Depot', double radius = 100}) =>
    CircleGeofence(id: 'c', name: name, center: depot, radiusMeters: radius);

PolygonGeofence polygon(List<(double, double)> xy, {String name = 'Yard'}) =>
    PolygonGeofence(
      id: 'p',
      name: name,
      vertices: [for (final (x, y) in xy) GeoPoint(y, x)],
    );

ValidationIssue? issueOf(Either<Failure, Object?> r) =>
    switch (r.getLeft().toNullable()) {
      ValidationFailure(:final issue) => issue,
      _ => null,
    };

void main() {
  late MockGeofenceRepository repo;
  setUpAll(() => registerFallbackValue(circle()));
  setUp(() {
    repo = MockGeofenceRepository();
    when(() => repo.saveGeofence(any())).thenAnswer((_) async => right(unit));
  });

  group('SaveGeofence', () {
    test('saves a valid circle and a valid polygon', () async {
      final save = SaveGeofence(repo);
      expect(await save(circle()), right<Failure, Unit>(unit));
      final square = polygon([(0, 0), (1, 0), (1, 1), (0, 1)]);
      expect(await save(square), right<Failure, Unit>(unit));
      verify(() => repo.saveGeofence(any())).called(2);
    });

    test('rejects a blank name without touching storage', () async {
      final r = await SaveGeofence(repo)(circle(name: '   '));
      expect(issueOf(r), ValidationIssue.emptyGeofenceName);
      verifyZeroInteractions(repo);
    });

    for (final radius in [9.9, 50000.1]) {
      test('rejects a ${radius}m radius', () async {
        final r = await SaveGeofence(repo)(circle(radius: radius));
        expect(issueOf(r), ValidationIssue.geofenceRadiusOutOfRange);
      });
    }

    test('accepts the radius limits themselves', () {
      expect(SaveGeofence.validate(circle(radius: 10)), isNull);
      expect(SaveGeofence.validate(circle(radius: 50000)), isNull);
    });

    test('a polygon with repeated points needs 3 distinct ones', () {
      final p = polygon([(0, 0), (1, 1), (0, 0)]);
      expect(SaveGeofence.validate(p), ValidationIssue.polygonTooFewVertices);
    });

    test('rejects a bow-tie polygon', () {
      final bowTie = polygon([(0, 0), (1, 1), (1, 0), (0, 1)]);
      expect(
        SaveGeofence.validate(bowTie),
        ValidationIssue.polygonSelfIntersecting,
      );
    });

    test('rejects a polygon whose vertex touches another edge', () {
      // The vertex (1, 0) lies on the edge (0, 0)-(2, 0).
      final p = polygon([(0, 0), (2, 0), (2, 1), (1, 0), (0, 1)]);
      expect(SaveGeofence.validate(p), ValidationIssue.polygonSelfIntersecting);
    });

    test('rejects a ring that doubles back along a line', () {
      // (0,0) -> (2,0) -> (1,0) retraces the first edge.
      final p = polygon([(0, 0), (2, 0), (1, 0), (1, 1)]);
      expect(SaveGeofence.validate(p), ValidationIssue.polygonSelfIntersecting);
    });

    test('accepts a concave polygon', () {
      final l = polygon([(0, 0), (2, 0), (2, 1), (1, 1), (1, 2), (0, 2)]);
      expect(SaveGeofence.validate(l), isNull);
    });
  });

  group('GetGeofenceEvents', () {
    test('rejects an empty or reversed range', () async {
      final r = await GetGeofenceEvents(repo)(TimeRange(t0, t0));
      expect(issueOf(r), ValidationIssue.invalidTimeRange);
      verifyZeroInteractions(repo);
    });

    test('rejects a range longer than 7 days', () async {
      final r = await GetGeofenceEvents(repo)(
        TimeRange(t0, t0.add(const Duration(days: 8))),
      );
      expect(issueOf(r), ValidationIssue.timeRangeTooLong);
    });

    test('passes filters through to the repository', () async {
      final range = TimeRange.day(t0);
      when(
        () => repo.getEvents(range, geofenceId: 'c', vehicleId: 'V001'),
      ).thenAnswer((_) async => right(const []));
      final r = await GetGeofenceEvents(repo)(
        range,
        geofenceId: 'c',
        vehicleId: 'V001',
      );
      expect(r.isRight(), isTrue);
    });
  });

  test('RecordGeofenceEvents skips storage for an empty batch', () async {
    expect(await RecordGeofenceEvents(repo)([]), right<Failure, Unit>(unit));
    verifyZeroInteractions(repo);
  });
}
