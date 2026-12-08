import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:fleet_tracker/core/error/failures.dart';
import 'package:fleet_tracker/core/network/api_client.dart';
import 'package:fleet_tracker/features/driver/data/datasources/position_upload_remote_data_source.dart';
import 'package:fleet_tracker/features/driver/data/repositories/position_upload_repository_impl.dart';
import 'package:fleet_tracker/features/tracking/data/datasources/not_configured_data_source.dart';
import 'package:fleet_tracker/features/tracking/data/models/vehicle_position_model.dart';
import 'package:fleet_tracker/simulator/fleet_simulator.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fixtures.dart';

class FakeAdapter implements HttpClientAdapter {
  FakeAdapter([this.status = 201]);

  final int status;
  RequestOptions? last;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    last = options;
    return ResponseBody.fromString(
      '{}',
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  group('REST upload', () {
    PositionUploadRepositoryImpl repo(FakeAdapter adapter) =>
        PositionUploadRepositoryImpl(
          PositionUploadRemoteDataSourceImpl(
            ApiClient.create(
              baseUrl: 'https://api.fleet.test/v1',
              readToken: () async => 'tok',
              adapter: adapter,
            ),
          ),
        );

    test('posts the batch with UTC times and the bearer token', () async {
      final adapter = FakeAdapter();
      final local = DateTime(2026, 3, 2, 8); // local time, no offset
      final result = await repo(adapter).upload('V 1', [
        pos(vehicleId: 'V 1', lat: -6.1, speed: 30, at: local, battery: null),
      ]);

      expect(result.isRight(), isTrue);
      final request = adapter.last!;
      expect(request.method, 'POST');
      expect(
        request.uri.toString(),
        'https://api.fleet.test/v1/vehicles/V%201/positions',
      );
      expect(request.headers['Authorization'], 'Bearer tok');
      final body = jsonDecode(jsonEncode(request.data)) as Map<String, dynamic>;
      final sent = (body['positions'] as List).single as Map<String, dynamic>;
      expect(sent['vehicle_id'], 'V 1');
      expect(sent['speed_kmh'], 30);
      expect(sent['recorded_at'], local.toUtc().toIso8601String());
      expect(sent['recorded_at'], endsWith('Z'));
    });

    test('maps HTTP errors to failures the flush understands', () async {
      final rejected = await repo(FakeAdapter(422)).upload('V001', [pos()]);
      expect(
        (rejected.getLeft().toNullable()! as ServerFailure).statusCode,
        422,
      );
      final expired = await repo(FakeAdapter(401)).upload('V001', [pos()]);
      expect(expired.getLeft().toNullable(), isA<SessionExpiredFailure>());
    });

    test('without a backend or simulator, uploads fail clearly', () async {
      final result = await const PositionUploadRepositoryImpl(
        NotConfiguredDataSource(),
      ).upload('V001', [pos()]);
      expect(
        result.getLeft().toNullable(),
        isA<RealtimeNotConfiguredFailure>(),
      );
    });
  });

  group('simulator', () {
    late FleetSimulator sim;
    final now = DateTime(2026, 3, 2, 12);
    setUp(() => sim = FleetSimulator(vehicleCount: 3, clock: () => now));
    tearDown(() => sim.dispose());

    VehiclePositionModel sample(int minutesAgo, {double lat = -6.1}) =>
        VehiclePositionModel.fromEntity(
          pos(
            lat: lat,
            at: now.subtract(Duration(minutes: minutesAgo)),
            speed: 20,
          ),
        );

    test('an uploaded vehicle shows live and stops being simulated', () async {
      final live = <List<VehiclePositionModel>>[];
      final sub = sim.watchPositions().listen(live.add);
      await Future<void>.delayed(Duration.zero);

      await sim.uploadPositions('V001', [sample(1), sample(0)]);
      await sim.uploadPositions('V001', [sample(0)]); // duplicate

      expect(
        [for (final p in live.last) p.recordedAt],
        [now.subtract(const Duration(minutes: 1)), now],
      );
      expect(live, hasLength(2), reason: 'snapshot, then one upload batch');
      expect([
        for (final p in sim.advance()) p.vehicleId,
      ], isNot(contains('V001')));
      await sub.cancel();

      // A new listener's snapshot starts at the uploaded position.
      final snapshot = await sim.watchPositions().first;
      expect(snapshot.firstWhere((p) => p.vehicleId == 'V001'), sample(0));
    });

    test('history switches to the uploaded track from the takeover', () async {
      final day = DateTime(2026, 3, 2);
      final before = await sim.fetchRoute('V001', day, now);
      await sim.uploadPositions('V001', [sample(30), sample(0)]);
      final after = await sim.fetchRoute('V001', day, now);

      final takeover = now.subtract(const Duration(minutes: 30));
      expect(after.where((p) => p.recordedAt.isBefore(takeover)), [
        for (final p in before)
          if (p.recordedAt.isBefore(takeover)) p,
      ]);
      expect(after.where((p) => !p.recordedAt.isBefore(takeover)), [
        sample(30),
        sample(0),
      ]);
      // Other vehicles are untouched.
      expect(
        await sim.fetchRoute('V002', day, now),
        await FleetSimulator(
          vehicleCount: 3,
          clock: () => now,
        ).fetchRoute('V002', day, now),
      );
    });
  });
}
