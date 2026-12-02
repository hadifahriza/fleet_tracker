import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/utils/time_range.dart';
import '../entities/geofence.dart';
import '../entities/geofence_event.dart';

abstract interface class GeofenceRepository {
  /// All zones, sorted by name. Emits again whenever a zone is saved or
  /// deleted.
  Stream<Either<Failure, List<Geofence>>> watchGeofences();

  /// Inserts the zone, or replaces the one with the same id.
  Future<Either<Failure, Unit>> saveGeofence(Geofence geofence);

  /// Deletes the zone and its events.
  Future<Either<Failure, Unit>> deleteGeofence(String id);

  /// Stores events. Saving an event that is already stored is a no-op.
  Future<Either<Failure, Unit>> saveEvents(List<GeofenceEvent> events);

  /// Events inside [range], oldest first, optionally for one zone and/or one
  /// vehicle.
  Future<Either<Failure, List<GeofenceEvent>>> getEvents(
    TimeRange range, {
    String? geofenceId,
    String? vehicleId,
  });
}
