import 'package:fleet_tracker/core/error/exceptions.dart';
import 'package:fleet_tracker/core/error/failures.dart';
import 'package:fleet_tracker/core/utils/time_range.dart';
import 'package:fleet_tracker/features/routes_history/data/datasources/route_history_local_data_source.dart';
import 'package:fleet_tracker/features/routes_history/data/datasources/route_history_remote_data_source.dart';
import 'package:fleet_tracker/features/routes_history/data/repositories/route_history_repository_impl.dart';
import 'package:fleet_tracker/features/tracking/data/datasources/tracking_remote_data_source.dart';
import 'package:fleet_tracker/features/tracking/data/models/vehicle_position_model.dart';
import 'package:fleet_tracker/features/tracking/data/repositories/tracking_repository_impl.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockRemote extends Mock implements RouteHistoryRemoteDataSource {}

class MockLocal extends Mock implements RouteHistoryLocalDataSource {}

class MockTrackingRemote extends Mock implements TrackingRemoteDataSource {}

void main() {
  final at = DateTime.utc(2026, 1, 1, 8);
  final model = VehiclePositionModel(
    vehicleId: 'V001',
    lat: -6.2,
    lng: 106.8,
    headingDeg: 90,
    speedKmh: 42.5,
    recordedAt: at,
    batteryPercent: 87,
  );

  group('VehiclePositionModel', () {
    test('parses the documented snake_case wire format', () {
      final parsed = VehiclePositionModel.fromJson({
        'vehicle_id': 'V001',
        'lat': -6.2,
        'lng': 106.8,
        'heading_deg': 90,
        'speed_kmh': 42.5,
        'battery_percent': 87,
        'recorded_at': '2026-01-01T08:00:00.000Z',
      });
      expect(parsed, model);
    });

    test('round-trips through the domain entity', () {
      final entity = model.toEntity();
      expect(entity.point.latitude, -6.2);
      expect(
        VehiclePositionModel.fromEntity(entity).recordedAt.toUtc(),
        model.recordedAt,
      );
    });
  });

  group('WebSocket frame decoding', () {
    test('decodes a positions frame', () {
      final frame =
          '{"positions":[{"vehicle_id":"V001","lat":-6.2,"lng":106.8,'
          '"heading_deg":90,"speed_kmh":42.5,"battery_percent":87,'
          '"recorded_at":"2026-01-01T08:00:00.000Z"}]}';
      expect(WebSocketTrackingDataSource.decodeFrame(frame), [model]);
    });

    test('skips malformed frames instead of throwing', () {
      expect(WebSocketTrackingDataSource.decodeFrame('not json'), isEmpty);
      expect(WebSocketTrackingDataSource.decodeFrame('[1,2]'), isEmpty);
      expect(
        WebSocketTrackingDataSource.decodeFrame('{"positions":[{"x":1}]}'),
        isEmpty,
      );
    });
  });

  group('TrackingRepositoryImpl', () {
    test('maps network errors to NetworkFailure', () async {
      final remote = MockTrackingRemote();
      when(
        remote.watchPositions,
      ).thenAnswer((_) => Stream.error(const NetworkException()));
      final events = await TrackingRepositoryImpl(
        remote,
      ).watchPositions().toList();
      expect(events.single.getLeft().toNullable(), isA<NetworkFailure>());
    });
  });

  group('RouteHistoryRepositoryImpl', () {
    late MockRemote remote;
    late MockLocal local;
    late RouteHistoryRepositoryImpl repo;
    final range = TimeRange(at, at.add(const Duration(hours: 1)));

    setUp(() {
      remote = MockRemote();
      local = MockLocal();
      repo = RouteHistoryRepositoryImpl(remote: remote, local: local);
      when(() => local.saveAll(any())).thenAnswer((_) async {});
    });

    test('fetches remotely and caches the result', () async {
      when(
        () => remote.fetchRoute('V001', range.start, range.end),
      ).thenAnswer((_) async => [model]);
      final r = await repo.getRoute('V001', range);
      expect(r.getRight().toNullable(), hasLength(1));
      verify(() => local.saveAll([model])).called(1);
    });

    test('falls back to the cache when offline', () async {
      when(
        () => remote.fetchRoute(any(), any(), any()),
      ).thenThrow(const NetworkException());
      when(
        () => local.getRoute('V001', range.start, range.end),
      ).thenAnswer((_) async => [model]);
      final r = await repo.getRoute('V001', range);
      expect(r.getRight().toNullable(), hasLength(1));
    });

    test('reports NetworkFailure when offline with an empty cache', () async {
      when(
        () => remote.fetchRoute(any(), any(), any()),
      ).thenThrow(const NetworkException());
      when(
        () => local.getRoute(any(), any(), any()),
      ).thenAnswer((_) async => []);
      final r = await repo.getRoute('V001', range);
      expect(r.getLeft().toNullable(), isA<NetworkFailure>());
    });

    test('a failed cache write does not fail the request', () async {
      when(
        () => remote.fetchRoute(any(), any(), any()),
      ).thenAnswer((_) async => [model]);
      when(() => local.saveAll(any())).thenThrow(const CacheException());
      final r = await repo.getRoute('V001', range);
      expect(r.isRight(), isTrue);
    });
  });
}
