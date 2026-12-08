import 'dart:async';
import 'dart:math' as math;

import 'package:fleet_tracker/core/error/exceptions.dart';
import 'package:fleet_tracker/core/error/failures.dart';
import 'package:fleet_tracker/core/utils/backoff.dart';
import 'package:fleet_tracker/core/utils/time_range.dart';
import 'package:fleet_tracker/features/routes_history/data/datasources/route_history_local_data_source.dart';
import 'package:fleet_tracker/features/routes_history/data/datasources/route_history_remote_data_source.dart';
import 'package:fleet_tracker/features/routes_history/data/repositories/route_history_repository_impl.dart';
import 'package:fleet_tracker/features/tracking/data/datasources/tracking_remote_data_source.dart';
import 'package:fleet_tracker/features/tracking/data/models/vehicle_position_model.dart';
import 'package:fleet_tracker/features/tracking/data/repositories/tracking_repository_impl.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

class MockRemote extends Mock implements RouteHistoryRemoteDataSource {}

class MockLocal extends Mock implements RouteHistoryLocalDataSource {}

class MockTrackingRemote extends Mock implements TrackingRemoteDataSource {}

class MockChannel extends Mock implements WebSocketChannel {}

class MockSink extends Mock implements WebSocketSink {}

/// Jitter factor of exactly 1, so backoff delays are predictable.
class _NoJitter implements math.Random {
  @override
  double nextDouble() => 0.5;
  @override
  bool nextBool() => false;
  @override
  int nextInt(int max) => 0;
}

/// One batch, then the connection drops.
Stream<List<VehiclePositionModel>> _thenDrop(
  List<VehiclePositionModel> batch,
) async* {
  yield batch;
  throw const NetworkException();
}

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
    late MockTrackingRemote remote;
    late List<Duration> waits;

    /// Answers each connection attempt with the next stream in [streams].
    TrackingRepositoryImpl repoWith(
      List<Stream<List<VehiclePositionModel>>> streams,
    ) {
      var attempt = 0;
      when(remote.watchPositions).thenAnswer((_) => streams[attempt++]);
      return TrackingRepositoryImpl(
        remote,
        backoff: ExponentialBackoff(
          base: const Duration(seconds: 1),
          max: const Duration(seconds: 4),
          random: _NoJitter(),
        ),
        sleep: (d) async => waits.add(d),
      );
    }

    setUp(() {
      remote = MockTrackingRemote();
      waits = [];
    });

    test('reports a lost connection, then reconnects and resumes', () async {
      final repo = repoWith([
        Stream.error(const NetworkException()),
        Stream.value([model]),
      ]);
      final events = await repo.watchPositions().toList();
      expect(events, hasLength(2));
      expect(events[0].getLeft().toNullable(), isA<NetworkFailure>());
      expect(events[1].getRight().toNullable(), hasLength(1));
      verify(remote.watchPositions).called(2);
    });

    test('backs off longer on each failure, up to the cap', () async {
      final repo = repoWith([
        for (var i = 0; i < 4; i++) Stream.error(const NetworkException()),
        const Stream.empty(),
      ]);
      await repo.watchPositions().toList();
      expect(waits, const [
        Duration(seconds: 1),
        Duration(seconds: 2),
        Duration(seconds: 4),
        Duration(seconds: 4),
      ]);
    });

    test('resets the backoff once a connection delivers data', () async {
      final repo = repoWith([
        Stream.error(const NetworkException()),
        Stream.error(const NetworkException()),
        _thenDrop([model]),
        const Stream.empty(),
      ]);
      await repo.watchPositions().toList();
      expect(waits, const [
        Duration(seconds: 1),
        Duration(seconds: 2),
        Duration(seconds: 1),
      ]);
    });

    test('a rejected token ends the stream as an expired session', () async {
      final repo = repoWith([Stream.error(const UnauthorizedException())]);
      final events = await repo.watchPositions().toList();
      expect(
        events.single.getLeft().toNullable(),
        isA<SessionExpiredFailure>(),
      );
      expect(waits, isEmpty);
    });

    test('does not retry a source that is not configured', () async {
      final repo = repoWith([
        Stream.error(const RealtimeNotConfiguredFailure()),
      ]);
      final events = await repo.watchPositions().toList();
      expect(
        events.single.getLeft().toNullable(),
        isA<RealtimeNotConfiguredFailure>(),
      );
      verify(remote.watchPositions).called(1);
    });
  });

  group('WebSocketTrackingDataSource', () {
    late MockChannel channel;
    late StreamController<Object?> frames;
    late List<Uri> connected;

    setUp(() {
      channel = MockChannel();
      frames = StreamController<Object?>();
      connected = [];
      final sink = MockSink();
      when(sink.close).thenAnswer((_) async {});
      when(() => channel.ready).thenAnswer((_) async {});
      when(() => channel.stream).thenAnswer((_) => frames.stream);
      when(() => channel.sink).thenReturn(sink);
    });

    WebSocketTrackingDataSource source() => WebSocketTrackingDataSource(
      url: 'wss://fleet.test/live',
      readToken: () async => 'abc',
      connect: (uri) {
        connected.add(uri);
        return channel;
      },
    );

    test('sends the token and decodes frames', () async {
      final batches = source().watchPositions();
      frames.add('{"positions":[]}');
      expect(await batches.first, isEmpty);
      expect(connected.single.queryParameters['token'], 'abc');
    });

    test('a closed socket is a lost connection', () async {
      when(() => channel.closeCode).thenReturn(1006);
      unawaited(frames.close());
      await expectLater(
        source().watchPositions(),
        emitsError(isA<NetworkException>()),
      );
    });

    test('a token rejected on close is unauthorized', () async {
      when(() => channel.closeCode).thenReturn(4401);
      unawaited(frames.close());
      await expectLater(
        source().watchPositions(),
        emitsError(isA<UnauthorizedException>()),
      );
    });

    test('a failed handshake is a lost connection', () async {
      when(() => channel.ready).thenAnswer((_) => Future.error('refused'));
      await expectLater(
        source().watchPositions(),
        emitsError(isA<NetworkException>()),
      );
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
