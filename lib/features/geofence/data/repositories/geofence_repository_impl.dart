import 'package:fpdart/fpdart.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/error/guard.dart';
import '../../../../core/utils/time_range.dart';
import '../../domain/entities/geofence.dart';
import '../../domain/entities/geofence_event.dart';
import '../../domain/repositories/geofence_repository.dart';
import '../datasources/geofence_local_data_source.dart';
import '../models/geofence_mapper.dart';

class GeofenceRepositoryImpl implements GeofenceRepository {
  const GeofenceRepositoryImpl(this._local);
  final GeofenceLocalDataSource _local;

  @override
  Stream<Either<Failure, List<Geofence>>> watchGeofences() async* {
    try {
      await for (final rows in _local.watchAll()) {
        yield Right([for (final row in rows) ?geofenceFromRow(row)]);
      }
    } on CacheException {
      yield const Left(CacheFailure());
    }
  }

  @override
  Future<Either<Failure, Unit>> saveGeofence(Geofence geofence) =>
      guard(() async {
        await _local.upsert(geofenceToCompanion(geofence));
        return unit;
      });

  @override
  Future<Either<Failure, Unit>> deleteGeofence(String id) => guard(() async {
    await _local.delete(id);
    return unit;
  });

  @override
  Future<Either<Failure, Unit>> saveEvents(List<GeofenceEvent> events) =>
      guard(() async {
        await _local.insertEvents([
          for (final e in events) geofenceEventToCompanion(e),
        ]);
        return unit;
      });

  @override
  Future<Either<Failure, List<GeofenceEvent>>> getEvents(
    TimeRange range, {
    String? geofenceId,
    String? vehicleId,
  }) => guard(() async {
    final rows = await _local.getEvents(
      range.start,
      range.end,
      geofenceId: geofenceId,
      vehicleId: vehicleId,
    );
    return [for (final row in rows) ?geofenceEventFromRow(row)];
  });
}
