import 'package:fleet_tracker/core/error/failures.dart';
import 'package:fleet_tracker/core/utils/time_range.dart';
import 'package:fleet_tracker/features/routes_history/domain/repositories/route_history_repository.dart';
import 'package:fleet_tracker/features/routes_history/domain/usecases/apply_retention_policy.dart';
import 'package:fleet_tracker/features/routes_history/domain/usecases/get_route_history.dart';
import 'package:fleet_tracker/features/routes_history/domain/usecases/interpolate_replay_frame.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fixtures.dart';

class MockRouteHistoryRepository extends Mock
    implements RouteHistoryRepository {}

void main() {
  late MockRouteHistoryRepository repo;
  setUpAll(() => registerFallbackValue(TimeRange(t0, t0)));
  setUp(() => repo = MockRouteHistoryRepository());

  group('GetRouteHistory', () {
    test('rejects an empty or inverted range before any I/O', () async {
      final r = await GetRouteHistory(repo)('V001', TimeRange(t0, t0));
      expect(
        (r.getLeft().toNullable()! as ValidationFailure).issue,
        ValidationIssue.invalidTimeRange,
      );
      verifyZeroInteractions(repo);
    });

    test('rejects ranges longer than 7 days', () async {
      final r = await GetRouteHistory(repo)(
        'V001',
        TimeRange(t0, t0.add(const Duration(days: 8))),
      );
      expect(
        (r.getLeft().toNullable()! as ValidationFailure).issue,
        ValidationIssue.timeRangeTooLong,
      );
    });

    test('sorts points and attaches a trip summary', () async {
      final points = track(
        start: t0,
        duration: const Duration(minutes: 10),
        speed: 30,
      );
      when(
        () => repo.getRoute('V001', any()),
      ).thenAnswer((_) async => Right(points.reversed.toList()));
      final r = await GetRouteHistory(repo)(
        'V001',
        TimeRange.last24Hours(t0.add(const Duration(hours: 1))),
      );
      final history = r.getRight().toNullable()!;
      expect(history.points.first.recordedAt, t0);
      expect(history.summary.trips, hasLength(1));
    });

    test('passes repository failures through', () async {
      when(
        () => repo.getRoute(any(), any()),
      ).thenAnswer((_) async => const Left(NetworkFailure()));
      final r = await GetRouteHistory(repo)(
        'V001',
        TimeRange(t0, t0.add(const Duration(hours: 1))),
      );
      expect(r.getLeft().toNullable(), isA<NetworkFailure>());
    });
  });

  group('InterpolateReplayFrame', () {
    const interpolate = InterpolateReplayFrame();
    final points = [
      pos(lat: 0, lng: 0, heading: 350, speed: 10, at: t0),
      pos(
        lat: 1,
        lng: 2,
        heading: 10,
        speed: 30,
        at: t0.add(const Duration(seconds: 10)),
      ),
      pos(lat: 2, lng: 2, at: t0.add(const Duration(seconds: 20))),
    ];

    test('clamps before the first and after the last sample', () {
      expect(
        interpolate(points, t0.subtract(const Duration(hours: 1))).point,
        points.first.point,
      );
      final end = interpolate(points, t0.add(const Duration(hours: 1)));
      expect(end.point, points.last.point);
      expect(end.segmentIndex, 2);
    });

    test('interpolates position and speed linearly', () {
      final f = interpolate(points, t0.add(const Duration(seconds: 5)));
      expect(f.point.latitude, closeTo(0.5, 1e-9));
      expect(f.point.longitude, closeTo(1, 1e-9));
      expect(f.speedKmh, closeTo(20, 1e-9));
      expect(f.segmentIndex, 0);
    });

    test('interpolates heading across north (350 -> 10 passes 0)', () {
      final f = interpolate(points, t0.add(const Duration(seconds: 5)));
      expect(f.headingDeg, closeTo(0, 1e-9));
    });

    test('lands exactly on a sample', () {
      final f = interpolate(points, t0.add(const Duration(seconds: 10)));
      expect(f.point, points[1].point);
      expect(f.segmentIndex, 1);
    });

    test('handles a full day of samples', () {
      final day = track(
        start: t0,
        duration: const Duration(hours: 24),
        speed: 30,
      );
      final f = interpolate(
        day,
        t0.add(const Duration(hours: 12, seconds: 15)),
      );
      expect(f.segmentIndex, 1440);
    });
  });

  group('ApplyRetentionPolicy', () {
    test('deletes samples older than the retention window', () async {
      when(
        () => repo.deleteCachedBefore(any()),
      ).thenAnswer((_) async => const Right(7));
      final r = await ApplyRetentionPolicy(
        repo,
        retentionDays: 30,
        clock: () => t0,
      )();
      expect(r, const Right<Failure, int>(7));
      verify(
        () => repo.deleteCachedBefore(t0.subtract(const Duration(days: 30))),
      ).called(1);
    });

    test('non-positive retention keeps everything', () async {
      final r = await ApplyRetentionPolicy(repo, retentionDays: 0)();
      expect(r, const Right<Failure, int>(0));
      verifyZeroInteractions(repo);
    });
  });
}
