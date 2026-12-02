import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/error/exceptions.dart';

/// Drift-backed storage for zones and their enter/exit log. Zones are kept
/// on the device only for now; a server sync can sit beside this later.
class GeofenceLocalDataSource {
  const GeofenceLocalDataSource(this._db);
  final AppDatabase _db;

  /// Errors from the underlying query surface as [CacheException].
  Stream<List<GeofenceRow>> watchAll() =>
      (_db.select(_db.geofences)..orderBy([
            (t) => OrderingTerm.asc(t.name),
            (t) => OrderingTerm.asc(t.id),
          ]))
          .watch()
          .handleError(
            (Object e) => throw CacheException(e),
            test: (e) => e is! CacheException,
          );

  Future<void> upsert(GeofencesCompanion row) =>
      _wrap(() => _db.into(_db.geofences).insertOnConflictUpdate(row));

  /// Removes the zone and its events in one transaction, so the log never
  /// points at a zone that no longer exists.
  Future<void> delete(String id) => _wrap(
    () => _db.transaction(() async {
      await (_db.delete(
        _db.geofenceEvents,
      )..where((t) => t.geofenceId.equals(id))).go();
      await (_db.delete(_db.geofences)..where((t) => t.id.equals(id))).go();
    }),
  );

  Future<void> insertEvents(List<GeofenceEventsCompanion> rows) => _wrap(
    () => _db.batch(
      (b) => b.insertAll(
        _db.geofenceEvents,
        rows,
        mode: InsertMode.insertOrIgnore,
      ),
    ),
  );

  Future<List<GeofenceEventRow>> getEvents(
    DateTime from,
    DateTime to, {
    String? geofenceId,
    String? vehicleId,
  }) => _wrap(() {
    final query = _db.select(_db.geofenceEvents)
      ..where((t) {
        var filter = t.recordedAt.isBetweenValues(from, to);
        if (geofenceId != null) filter &= t.geofenceId.equals(geofenceId);
        if (vehicleId != null) filter &= t.vehicleId.equals(vehicleId);
        return filter;
      })
      ..orderBy([
        (t) => OrderingTerm.asc(t.recordedAt),
        (t) => OrderingTerm.asc(t.vehicleId),
      ]);
    return query.get();
  });

  Future<T> _wrap<T>(Future<T> Function() body) async {
    try {
      return await body();
    } catch (e) {
      throw CacheException(e);
    }
  }
}
