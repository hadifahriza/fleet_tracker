import 'package:drift/native.dart';
import 'package:fleet_tracker/core/database/app_database.dart';
import 'package:fleet_tracker/core/error/failures.dart';
import 'package:fleet_tracker/core/network/api_client.dart';
import 'package:fleet_tracker/core/utils/geo.dart';
import 'package:fleet_tracker/features/driver/data/datasources/itinerary_local_data_source.dart';
import 'package:fleet_tracker/features/driver/data/datasources/routing_remote_data_source.dart';
import 'package:fleet_tracker/features/driver/data/datasources/stops_remote_data_source.dart';
import 'package:fleet_tracker/features/driver/data/models/stop_model.dart';
import 'package:fleet_tracker/features/driver/data/repositories/itinerary_repositories_impl.dart';
import 'package:fleet_tracker/features/driver/domain/entities/destination.dart';
import 'package:fleet_tracker/simulator/fleet_simulator.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fixtures.dart';

class _MockApi extends Mock implements ApiClient {}

class _FakeStops implements StopsRemoteDataSource {
  List<StopModel> stops = const [];
  Object? error;

  @override
  Future<List<StopModel>> fetchStops(String vehicleId, DateTime day) async {
    if (error case final e?) throw e;
    return stops;
  }

  @override
  Future<List<StopModel>> saveStops(
    String vehicleId,
    DateTime day,
    List<StopDraftModel> stops,
  ) => throw UnimplementedError();
}

void main() {
  const a = GeoPoint(-6.17, 106.82);
  const b = GeoPoint(-6.18, 106.83);

  group('ItineraryRepositoryImpl on SQLite', () {
    late AppDatabase db;
    late _FakeStops remote;
    late ItineraryRepositoryImpl repo;
    var now = t0;

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
      remote = _FakeStops();
      repo = ItineraryRepositoryImpl(
        local: ItineraryLocalDataSource(db),
        remote: remote,
        clock: () => now,
      );
    });
    tearDown(() => db.close());

    Future<List<Destination>> list() async =>
        (await repo.destinations()).getOrElse((f) => throw f);

    test('assigned stops in server order, then own stops', () async {
      await repo.addOwn('Lunch', a);
      now = t0.add(const Duration(minutes: 1));
      await repo.addOwn('Fuel', b);
      remote.stops = const [
        StopModel(id: 's2', name: 'Second', lat: -6.1, lng: 106.8),
        StopModel(id: 's1', name: 'First', lat: -6.2, lng: 106.9),
      ];
      await repo.refreshAssigned('V001', t0);

      final stops = await list();
      expect(
        [for (final s in stops) s.name],
        ['Second', 'First', 'Lunch', 'Fuel'],
      );
      expect(stops.first.id, 'a:s2');
      expect(stops.first.point, const GeoPoint(-6.1, 106.8));
    });

    test(
      'refreshing keeps arrivals and drops stops the server removed',
      () async {
        remote.stops = const [
          StopModel(id: 's1', name: 'One', lat: -6.1, lng: 106.8),
          StopModel(id: 's2', name: 'Two', lat: -6.2, lng: 106.8),
        ];
        await repo.refreshAssigned('V001', t0);
        await repo.markArrived('a:s1', t0);
        remote.stops = const [
          StopModel(id: 's1', name: 'One', lat: -6.1, lng: 106.8),
          StopModel(id: 's3', name: 'Three', lat: -6.3, lng: 106.8),
        ];
        await repo.refreshAssigned('V001', t0);

        final stops = await list();
        expect([for (final s in stops) s.id], ['a:s1', 'a:s3']);
        expect(stops.first.arrivedAt, t0);
        expect(stops.last.arrivedAt, isNull);
      },
    );

    test('a failed refresh leaves the stored list alone', () async {
      remote.stops = const [
        StopModel(id: 's1', name: 'One', lat: -6.1, lng: 106.8),
      ];
      await repo.refreshAssigned('V001', t0);
      remote.error = const RealtimeNotConfiguredFailure();

      final r = await repo.refreshAssigned('V001', t0);

      expect(r.getLeft().toNullable(), isA<RealtimeNotConfiguredFailure>());
      expect(await list(), hasLength(1));
    });

    test('remove and clear', () async {
      final own = (await repo.addOwn('Lunch', a)).getOrElse((f) => throw f);
      remote.stops = const [
        StopModel(id: 's1', name: 'One', lat: -6.1, lng: 106.8),
      ];
      await repo.refreshAssigned('V001', t0);
      await repo.remove(own.id);
      expect([for (final s in await list()) s.id], ['a:s1']);
      await repo.clear();
      expect(await list(), isEmpty);
    });
  });

  group('StopModel', () {
    test('reads {id, name, lat, lng}', () {
      final s = StopModel.fromJson({
        'id': '7',
        'name': 'Pasar',
        'lat': -6.2,
        'lng': 106,
      });
      expect(s.toEntity().point, const GeoPoint(-6.2, 106));
    });

    test('rejects a malformed item', () {
      expect(
        () => StopModel.fromJson({'id': 7, 'name': 'x', 'lat': 0, 'lng': 0}),
        throwsFormatException,
      );
    });
  });

  test('REST stops: GET /vehicles/{id}/stops?date=YYYY-MM-DD', () async {
    final api = _MockApi();
    when(() => api.get(any(), query: any(named: 'query'))).thenAnswer(
      (_) async => [
        {'id': '1', 'name': 'Pasar', 'lat': -6.2, 'lng': 106.8},
      ],
    );

    final stops = await StopsRemoteDataSourceImpl(
      api,
    ).fetchStops('V 1', DateTime(2026, 3, 2, 14));

    expect(stops.single.name, 'Pasar');
    verify(
      () => api.get('/vehicles/V%201/stops', query: {'date': '2026-03-02'}),
    ).called(1);
  });

  test('REST stops: PUT replaces the day with {id?, name, lat, lng}', () async {
    final api = _MockApi();
    when(
      () => api.put(
        any(),
        body: any(named: 'body'),
        query: any(named: 'query'),
      ),
    ).thenAnswer(
      (_) async => [
        {'id': '1', 'name': 'Pasar', 'lat': -6.2, 'lng': 106.8},
        {'id': '9', 'name': 'Gudang', 'lat': -6.3, 'lng': 106.9},
      ],
    );

    final saved = await StopsRemoteDataSourceImpl(api)
        .saveStops('V 1', DateTime(2026, 3, 2), const [
          StopDraftModel(id: '1', name: 'Pasar', lat: -6.2, lng: 106.8),
          StopDraftModel(name: 'Gudang', lat: -6.3, lng: 106.9),
        ]);

    expect(saved.last.id, '9');
    verify(
      () => api.put(
        '/vehicles/V%201/stops',
        query: {'date': '2026-03-02'},
        body: [
          {'id': '1', 'name': 'Pasar', 'lat': -6.2, 'lng': 106.8},
          {'name': 'Gudang', 'lat': -6.3, 'lng': 106.9},
        ],
      ),
    ).called(1);
  });

  group('OSRM', () {
    test('parses the route geometry, distance and duration', () {
      final plan = OsrmRoutingDataSource.parse({
        'code': 'Ok',
        'routes': [
          {
            'distance': 1234.5,
            'duration': 300.4,
            'geometry': {
              'type': 'LineString',
              'coordinates': [
                [106.82, -6.17],
                [106.83, -6.18],
              ],
            },
          },
        ],
      });
      expect(plan.points, [a, b]);
      expect(plan.distanceMeters, 1234.5);
      expect(plan.duration, const Duration(seconds: 300));
      expect(plan.followsRoads, isTrue);
    });

    test('"no route" is an error', () {
      expect(
        () => OsrmRoutingDataSource.parse({
          'code': 'NoRoute',
          'routes': <Object>[],
        }),
        throwsFormatException,
      );
    });

    test('asks for lng,lat pairs with the full geometry', () async {
      final api = _MockApi();
      when(() => api.get(any(), query: any(named: 'query'))).thenAnswer(
        (_) async => {
          'code': 'Ok',
          'routes': [
            {
              'distance': 1,
              'duration': 1,
              'geometry': {
                'coordinates': [
                  [106.82, -6.17],
                  [106.83, -6.18],
                ],
              },
            },
          ],
        },
      );
      final routing = RoutingRepositoryImpl(OsrmRoutingDataSource(api));

      final r = await routing.route(a, b);

      expect(r.isRight(), isTrue);
      verify(
        () => api.get(
          '/route/v1/driving/106.82,-6.17;106.83,-6.18',
          query: {'overview': 'full', 'geometries': 'geojson'},
        ),
      ).called(1);
    });
  });

  group('simulator stops', () {
    final sim = FleetSimulator(vehicleCount: 5);
    tearDown(sim.dispose);

    test('a round of named stops that ends at the home depot', () async {
      final stops = await sim.fetchStops('V001', DateTime(2026, 3, 2));
      expect(stops.length, inInclusiveRange(6, 9));
      expect(stops.map((s) => s.id).toSet(), hasLength(stops.length));
      final depot = sim.network.homeDepotFor('V001');
      expect(stops.last.id, 'place-${depot.id}');
      expect(stops.every((s) => s.name.isNotEmpty), isTrue);
    });

    test('the same vehicle and day always get the same round', () async {
      final day = DateTime(2026, 3, 2);
      final first = await sim.fetchStops('V001', day);
      final again = await sim.fetchStops('V001', day);
      final other = await sim.fetchStops('V001', DateTime(2026, 3, 3));
      expect([for (final s in again) s.id], [for (final s in first) s.id]);
      expect([
        for (final s in other) s.id,
      ], isNot([for (final s in first) s.id]));
    });

    test('an assigned round replaces the generated one for that day', () async {
      final day = DateTime(2026, 3, 4);
      final generated = await sim.fetchStops('V002', day);
      final saved = await sim.saveStops('V002', day, [
        StopDraftModel(
          id: generated.first.id,
          name: 'Kept',
          lat: generated.first.lat,
          lng: generated.first.lng,
        ),
        const StopDraftModel(name: 'New', lat: -6.2, lng: 106.8),
      ]);

      expect(saved.first.id, generated.first.id);
      expect(saved.last.id, startsWith('admin-'));
      final fetched = await sim.fetchStops('V002', DateTime(2026, 3, 4, 9));
      expect([for (final s in fetched) s.name], ['Kept', 'New']);
      final otherDay = await sim.fetchStops('V002', DateTime(2026, 3, 5));
      expect(otherDay.length, greaterThan(2));
    });
  });
}
