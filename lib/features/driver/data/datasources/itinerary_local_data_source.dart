import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/utils/geo.dart';
import '../../domain/entities/destination.dart';

/// Drift access for the shift's destinations (`itinerary_stops`).
class ItineraryLocalDataSource {
  const ItineraryLocalDataSource(this._db);
  final AppDatabase _db;

  static const assignedPrefix = 'a:';
  static const ownPrefix = 'o:';

  Future<T> _run<T>(Future<T> Function() body) async {
    try {
      return await body();
    } catch (e) {
      throw CacheException(e);
    }
  }

  /// Assigned stops first (server order), then own stops (oldest first).
  Future<List<Destination>> all() => _run(() async {
    final rows =
        await (_db.select(_db.itineraryStops)..orderBy([
              (t) => OrderingTerm.asc(t.isOwn),
              (t) => OrderingTerm.asc(t.sortOrder),
            ]))
            .get();
    return [for (final r in rows) _toEntity(r)];
  });

  /// Replaces the assigned stops with [stops], keeping the arrival time of
  /// any stop that is still on the list.
  Future<void> replaceAssigned(List<AssignedStop> stops) => _run(
    () => _db.transaction(() async {
      final existing = await (_db.select(
        _db.itineraryStops,
      )..where((t) => t.isOwn.equals(false))).get();
      final arrived = {for (final r in existing) r.id: r.arrivedAt};
      await (_db.delete(
        _db.itineraryStops,
      )..where((t) => t.isOwn.equals(false))).go();
      for (final (i, s) in stops.indexed) {
        final id = '$assignedPrefix${s.id}';
        await _db
            .into(_db.itineraryStops)
            .insertOnConflictUpdate(
              ItineraryStopsCompanion.insert(
                id: id,
                name: s.name,
                latitude: s.point.latitude,
                longitude: s.point.longitude,
                isOwn: false,
                sortOrder: i,
                arrivedAt: Value(arrived[id]),
              ),
            );
      }
    }),
  );

  Future<Destination> addOwn(String name, GeoPoint point, DateTime now) =>
      _run(() async {
        final order = now.microsecondsSinceEpoch;
        final id = '$ownPrefix$order';
        await _db
            .into(_db.itineraryStops)
            .insert(
              ItineraryStopsCompanion.insert(
                id: id,
                name: name,
                latitude: point.latitude,
                longitude: point.longitude,
                isOwn: true,
                sortOrder: order,
              ),
            );
        return Destination(id: id, name: name, point: point, isOwn: true);
      });

  Future<void> remove(String id) => _run(
    () => (_db.delete(_db.itineraryStops)..where((t) => t.id.equals(id))).go(),
  );

  Future<void> markArrived(String id, DateTime at) => _run(
    () => (_db.update(_db.itineraryStops)..where((t) => t.id.equals(id))).write(
      ItineraryStopsCompanion(arrivedAt: Value(at)),
    ),
  );

  Future<void> clear() => _run(() => _db.delete(_db.itineraryStops).go());

  static Destination _toEntity(ItineraryStopRow r) => Destination(
    id: r.id,
    name: r.name,
    point: GeoPoint(r.latitude, r.longitude),
    isOwn: r.isOwn,
    arrivedAt: r.arrivedAt,
  );
}
