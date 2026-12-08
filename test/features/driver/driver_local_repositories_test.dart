import 'package:drift/native.dart';
import 'package:fleet_tracker/core/database/app_database.dart';
import 'package:fleet_tracker/core/error/failures.dart';
import 'package:fleet_tracker/features/driver/data/datasources/driver_local_data_source.dart';
import 'package:fleet_tracker/features/driver/data/repositories/driver_local_repositories.dart';
import 'package:fleet_tracker/features/driver/domain/entities/driver_shift.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fixtures.dart';

void main() {
  late AppDatabase db;
  late PositionQueueRepositoryImpl queue;
  late DriverShiftRepositoryImpl shifts;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    final local = DriverLocalDataSource(db);
    queue = PositionQueueRepositoryImpl(local);
    shifts = DriverShiftRepositoryImpl(local);
  });
  tearDown(() => db.close());

  Future<void> enqueueAt(List<int> seconds, {String vehicle = 'V001'}) async {
    for (final s in seconds) {
      await queue.enqueue(
        pos(
          vehicleId: vehicle,
          at: t0.add(Duration(seconds: s)),
          battery: null,
        ),
      );
    }
  }

  List<int> secondsOf(Iterable<DateTime> times) => [
    for (final t in times) t.difference(t0).inSeconds,
  ];

  group('queue', () {
    test('returns samples oldest first, with every field', () async {
      await queue.enqueue(
        pos(lat: -6.1, lng: 106.7, heading: 45, speed: 30, battery: 70),
      );
      await enqueueAt([30, 60]);

      final items = (await queue.oldest(2)).getOrElse((f) => fail('$f'));
      expect(secondsOf([for (final q in items) q.position.recordedAt]), [
        0,
        30,
      ]);
      expect(
        items.first.position,
        pos(lat: -6.1, lng: 106.7, heading: 45, speed: 30, battery: 70),
      );
      expect(items.first.id, lessThan(items.last.id));
    });

    test('the same fix is queued only once', () async {
      await enqueueAt([0, 0, 30]);
      expect((await queue.count()).getOrElse((f) => -1), 2);
    });

    test('removes by id', () async {
      await enqueueAt([0, 30, 60]);
      final first = (await queue.oldest(1)).getOrElse((f) => fail('$f'));
      await queue.remove([first.single.id]);

      final rest = (await queue.oldest(10)).getOrElse((f) => fail('$f'));
      expect(secondsOf([for (final q in rest) q.position.recordedAt]), [
        30,
        60,
      ]);
    });

    test('trimming keeps the newest samples', () async {
      await enqueueAt([0, 30, 60, 90, 120]);

      expect((await queue.trimTo(3)).getOrElse((f) => -1), 2);
      expect((await queue.trimTo(3)).getOrElse((f) => -1), 0);
      final rest = (await queue.oldest(10)).getOrElse((f) => fail('$f'));
      expect(secondsOf([for (final q in rest) q.position.recordedAt]), [
        60,
        90,
        120,
      ]);
      expect((await queue.trimTo(0)).getOrElse((f) => -1), 3);
    });

    test('storage errors become CacheFailure', () async {
      await db.customStatement('DROP TABLE queued_positions');
      final r = await queue.enqueue(pos());
      expect(r.getLeft().toNullable(), isA<CacheFailure>());
    });
  });

  group('shift', () {
    test('saves, reads back and clears the shift', () async {
      expect(
        (await shifts.currentShift()).getOrElse((f) => fail('$f')),
        isNull,
      );

      final shift = DriverShift(vehicleId: 'V001', startedAt: t0);
      await shifts.saveShift(shift);
      expect((await shifts.currentShift()).getOrElse((f) => fail('$f')), shift);

      await shifts.clearShift();
      expect(
        (await shifts.currentShift()).getOrElse((f) => fail('$f')),
        isNull,
      );
    });

    test('does not touch the other settings', () async {
      await db
          .into(db.settingEntries)
          .insert(
            SettingEntriesCompanion.insert(key: 'theme_mode', value: 'dark'),
          );
      await shifts.saveShift(DriverShift(vehicleId: 'V001', startedAt: t0));
      await shifts.clearShift();

      final rows = await db.select(db.settingEntries).get();
      expect([for (final r in rows) r.key], ['theme_mode']);
    });
  });

  test(
    'upgrading a v2 database adds the newer tables and keeps zones',
    () async {
      final v2 = AppDatabase(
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
              'CREATE TABLE geofences (id TEXT NOT NULL, name TEXT NOT NULL, '
              'shape TEXT NOT NULL, center_latitude REAL, '
              'center_longitude REAL, radius_meters REAL, vertices_json TEXT, '
              'PRIMARY KEY (id))',
            );
            raw.execute(
              "INSERT INTO geofences VALUES ('c1', 'Depot', 'circle', "
              '-6.2, 106.8, 500, NULL)',
            );
            raw.execute(
              'CREATE TABLE geofence_events (geofence_id TEXT NOT NULL, '
              'vehicle_id TEXT NOT NULL, transition TEXT NOT NULL, '
              'recorded_at INTEGER NOT NULL, latitude REAL NOT NULL, '
              'longitude REAL NOT NULL, '
              'PRIMARY KEY (geofence_id, vehicle_id, recorded_at))',
            );
            raw.execute('PRAGMA user_version = 2');
          },
        ),
      );
      addTearDown(v2.close);
      final upgraded = PositionQueueRepositoryImpl(DriverLocalDataSource(v2));

      await upgraded.enqueue(pos());
      expect((await upgraded.count()).getOrElse((f) => -1), 1);
      final zones = await v2.select(v2.geofences).get();
      expect(zones.single.name, 'Depot');
      final version = await v2.customSelect('PRAGMA user_version').getSingle();
      expect(version.data.values.single, 4);
    },
  );
}
