import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/utils/geo.dart';
import '../../../tracking/domain/entities/vehicle_position.dart';
import '../../domain/entities/driver_shift.dart';
import '../../domain/entities/queued_position.dart';

/// Drift access for driver mode: the offline queue (`queued_positions`)
/// and the current shift (two keys in `setting_entries`).
class DriverLocalDataSource {
  const DriverLocalDataSource(this._db);
  final AppDatabase _db;

  static const _shiftVehicleKey = 'driver_shift_vehicle_id';
  static const _shiftStartedKey = 'driver_shift_started_at';

  Future<T> _run<T>(Future<T> Function() body) async {
    try {
      return await body();
    } catch (e) {
      throw CacheException(e);
    }
  }

  Future<void> enqueue(VehiclePosition p) => _run(
    () => _db
        .into(_db.queuedPositions)
        .insert(
          QueuedPositionsCompanion.insert(
            vehicleId: p.vehicleId,
            latitude: p.point.latitude,
            longitude: p.point.longitude,
            headingDeg: p.headingDeg,
            speedKmh: p.speedKmh,
            batteryPercent: Value(p.batteryPercent),
            recordedAt: p.recordedAt,
          ),
          mode: InsertMode.insertOrIgnore,
        ),
  );

  Future<List<QueuedPosition>> oldest(int limit) => _run(() async {
    final rows =
        await (_db.select(_db.queuedPositions)
              ..orderBy([(t) => OrderingTerm.asc(t.id)])
              ..limit(limit))
            .get();
    return [for (final r in rows) _toQueued(r)];
  });

  Future<void> remove(List<int> ids) => _run(
    () => (_db.delete(_db.queuedPositions)..where((t) => t.id.isIn(ids))).go(),
  );

  Future<int> count() => _run(() async {
    final count = _db.queuedPositions.id.count();
    final row = await (_db.selectOnly(
      _db.queuedPositions,
    )..addColumns([count])).getSingle();
    return row.read(count) ?? 0;
  });

  /// Deletes everything older than the newest [max] rows.
  Future<int> trimTo(int max) => _run(() async {
    if (max <= 0) return _db.delete(_db.queuedPositions).go();
    final total = await count();
    if (total <= max) return 0;
    final cutoff =
        await (_db.selectOnly(_db.queuedPositions)
              ..addColumns([_db.queuedPositions.id])
              ..orderBy([OrderingTerm.desc(_db.queuedPositions.id)])
              ..limit(1, offset: max - 1))
            .getSingle();
    final keepFrom = cutoff.read(_db.queuedPositions.id)!;
    return (_db.delete(
      _db.queuedPositions,
    )..where((t) => t.id.isSmallerThanValue(keepFrom))).go();
  });

  Future<DriverShift?> readShift() => _run(() async {
    final rows = await (_db.select(
      _db.settingEntries,
    )..where((t) => t.key.isIn([_shiftVehicleKey, _shiftStartedKey]))).get();
    final values = {for (final r in rows) r.key: r.value};
    final vehicleId = values[_shiftVehicleKey];
    final startedAt = DateTime.tryParse(values[_shiftStartedKey] ?? '');
    if (vehicleId == null || startedAt == null) return null;
    return DriverShift(vehicleId: vehicleId, startedAt: startedAt.toLocal());
  });

  Future<void> writeShift(DriverShift shift) => _run(
    () => _db.batch((b) {
      b.insertAllOnConflictUpdate(_db.settingEntries, [
        SettingEntriesCompanion.insert(
          key: _shiftVehicleKey,
          value: shift.vehicleId,
        ),
        SettingEntriesCompanion.insert(
          key: _shiftStartedKey,
          value: shift.startedAt.toUtc().toIso8601String(),
        ),
      ]);
    }),
  );

  Future<void> clearShift() => _run(
    () => (_db.delete(
      _db.settingEntries,
    )..where((t) => t.key.isIn([_shiftVehicleKey, _shiftStartedKey]))).go(),
  );

  static QueuedPosition _toQueued(QueuedPositionRow r) => QueuedPosition(
    id: r.id,
    position: VehiclePosition(
      vehicleId: r.vehicleId,
      point: GeoPoint(r.latitude, r.longitude),
      headingDeg: r.headingDeg,
      speedKmh: r.speedKmh,
      recordedAt: r.recordedAt,
      batteryPercent: r.batteryPercent,
    ),
  );
}
