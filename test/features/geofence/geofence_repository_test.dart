import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:fleet_tracker/core/database/app_database.dart';
import 'package:fleet_tracker/core/error/failures.dart';
import 'package:fleet_tracker/core/utils/geo.dart';
import 'package:fleet_tracker/core/utils/time_range.dart';
import 'package:fleet_tracker/features/geofence/data/datasources/geofence_local_data_source.dart';
import 'package:fleet_tracker/features/geofence/data/repositories/geofence_repository_impl.dart';
import 'package:fleet_tracker/features/geofence/domain/entities/geofence.dart';
import 'package:fleet_tracker/features/geofence/domain/entities/geofence_event.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fixtures.dart';

const depot = GeoPoint(-6.2, 106.8);
const circle = CircleGeofence(
  id: 'c1',
  name: 'Depot',
  center: depot,
  radiusMeters: 150,
);
final polygon = PolygonGeofence(
  id: 'p1',
  name: 'Airport',
  vertices: const [
    GeoPoint(-6.10, 106.60),
    GeoPoint(-6.10, 106.70),
    GeoPoint(-6.15, 106.70),
  ],
);

GeofenceEvent event(
  String zone,
  int minutes, {
  String vehicle = 'V001',
  GeofenceTransition transition = GeofenceTransition.enter,
}) => GeofenceEvent(
  geofenceId: zone,
  vehicleId: vehicle,
  transition: transition,
  at: t0.add(Duration(minutes: minutes)),
  point: depot,
);

void main() {
  late AppDatabase db;
  late GeofenceRepositoryImpl repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = GeofenceRepositoryImpl(GeofenceLocalDataSource(db));
  });
  tearDown(() => db.close());

  Future<List<Geofence>> zones() async =>
      (await repo.watchGeofences().first).getOrElse((f) => throw f);

  test('circle and polygon round-trip, sorted by name', () async {
    await repo.saveGeofence(circle);
    await repo.saveGeofence(polygon);
    expect(await zones(), [polygon, circle]);
  });

  test('saving the same id replaces the zone', () async {
    await repo.saveGeofence(circle);
    const moved = CircleGeofence(
      id: 'c1',
      name: 'Depot (new)',
      center: GeoPoint(-6.3, 106.9),
      radiusMeters: 300,
    );
    await repo.saveGeofence(moved);
    expect(await zones(), [moved]);
  });

  test('the zone list updates when a zone is added', () async {
    final updates = repo.watchGeofences().map(
      (r) => r.getOrElse((f) => throw f).length,
    );
    final expectation = expectLater(updates, emitsInOrder([0, 1]));
    await Future<void>.delayed(Duration.zero);
    await repo.saveGeofence(circle);
    await expectation;
  });

  test('a corrupt row is skipped instead of failing the list', () async {
    await repo.saveGeofence(circle);
    await db
        .into(db.geofences)
        .insert(
          GeofencesCompanion.insert(
            id: 'bad',
            name: 'Broken',
            shape: 'polygon',
            verticesJson: const Value('not json'),
          ),
        );
    expect(await zones(), [circle]);
  });

  test('events are stored once and filtered by zone and vehicle', () async {
    await repo.saveGeofence(circle);
    await repo.saveGeofence(polygon);
    final events = [
      event('c1', 1),
      event('c1', 5, transition: GeofenceTransition.exit),
      event('p1', 3, vehicle: 'V002'),
    ];
    await repo.saveEvents(events);
    await repo.saveEvents(events); // duplicates are ignored

    final day = TimeRange.day(t0);
    final all = (await repo.getEvents(day)).getOrElse((f) => throw f);
    expect(all, [events[0], events[2], events[1]]);

    final c1 = (await repo.getEvents(
      day,
      geofenceId: 'c1',
    )).getOrElse((f) => throw f);
    expect(c1, [events[0], events[1]]);

    final v2 = (await repo.getEvents(
      day,
      vehicleId: 'V002',
    )).getOrElse((f) => throw f);
    expect(v2, [events[2]]);

    final outside = (await repo.getEvents(
      TimeRange(
        t0.add(const Duration(hours: 1)),
        t0.add(const Duration(hours: 2)),
      ),
    )).getOrElse((f) => throw f);
    expect(outside, isEmpty);
  });

  test('deleting a zone also deletes its events', () async {
    await repo.saveGeofence(circle);
    await repo.saveGeofence(polygon);
    await repo.saveEvents([event('c1', 1), event('p1', 2)]);

    await repo.deleteGeofence('c1');

    expect(await zones(), [polygon]);
    final left = (await repo.getEvents(
      TimeRange.day(t0),
    )).getOrElse((f) => throw f);
    expect([for (final e in left) e.geofenceId], ['p1']);
  });

  test('storage errors become CacheFailure', () async {
    await db.customStatement('DROP TABLE geofences');
    final r = await repo.saveGeofence(circle);
    expect(r.getLeft().toNullable(), isA<CacheFailure>());
  });

  test('upgrading a v1 database adds the geofence tables', () async {
    // Recreate the MVP schema, marked as version 1.
    final v1 = AppDatabase(
      NativeDatabase.memory(
        setup: (raw) {
          raw.execute(
            'CREATE TABLE position_samples (vehicle_id TEXT NOT NULL, '
            'latitude REAL NOT NULL, longitude REAL NOT NULL, '
            'heading_deg REAL NOT NULL, speed_kmh REAL NOT NULL, '
            'battery_percent INTEGER, recorded_at INTEGER NOT NULL, '
            'PRIMARY KEY (vehicle_id, recorded_at))',
          );
          raw.execute(
            'CREATE TABLE setting_entries (key TEXT NOT NULL, '
            'value TEXT NOT NULL, PRIMARY KEY (key))',
          );
          raw.execute(
            "INSERT INTO setting_entries VALUES ('theme_mode', 'dark')",
          );
          raw.execute('PRAGMA user_version = 1');
        },
      ),
    );
    addTearDown(v1.close);
    final upgraded = GeofenceRepositoryImpl(GeofenceLocalDataSource(v1));

    await upgraded.saveGeofence(circle);
    await upgraded.saveEvents([event('c1', 1)]);

    final settings = await v1.select(v1.settingEntries).get();
    expect(settings.single.value, 'dark');
    final version = await v1.customSelect('PRAGMA user_version').getSingle();
    expect(version.data.values.single, v1.schemaVersion);
  });
}
