import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/error/exceptions.dart';
import '../../../tracking/data/models/vehicle_position_model.dart';

/// Drift-backed cache of position samples for offline replay.
class RouteHistoryLocalDataSource {
  const RouteHistoryLocalDataSource(this._db);
  final AppDatabase _db;

  Future<List<VehiclePositionModel>> getRoute(
    String vehicleId,
    DateTime from,
    DateTime to,
  ) => _wrap(() async {
    final query = _db.select(_db.positionSamples)
      ..where(
        (t) =>
            t.vehicleId.equals(vehicleId) &
            t.recordedAt.isBetweenValues(from, to),
      )
      ..orderBy([(t) => OrderingTerm.asc(t.recordedAt)]);
    final rows = await query.get();
    return [
      for (final r in rows)
        VehiclePositionModel(
          vehicleId: r.vehicleId,
          lat: r.latitude,
          lng: r.longitude,
          headingDeg: r.headingDeg,
          speedKmh: r.speedKmh,
          recordedAt: r.recordedAt,
          batteryPercent: r.batteryPercent,
        ),
    ];
  });

  Future<void> saveAll(List<VehiclePositionModel> samples) => _wrap(
    () => _db.batch((b) {
      b.insertAllOnConflictUpdate(_db.positionSamples, [
        for (final s in samples)
          PositionSamplesCompanion.insert(
            vehicleId: s.vehicleId,
            latitude: s.lat,
            longitude: s.lng,
            headingDeg: s.headingDeg,
            speedKmh: s.speedKmh,
            recordedAt: s.recordedAt,
            batteryPercent: Value(s.batteryPercent),
          ),
      ]);
    }),
  );

  Future<int> deleteBefore(DateTime cutoff) => _wrap(
    () => (_db.delete(
      _db.positionSamples,
    )..where((t) => t.recordedAt.isSmallerThanValue(cutoff))).go(),
  );

  Future<T> _wrap<T>(Future<T> Function() body) async {
    try {
      return await body();
    } catch (e) {
      throw CacheException(e);
    }
  }
}
