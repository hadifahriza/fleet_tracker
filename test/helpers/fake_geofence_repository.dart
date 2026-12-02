import 'dart:async';

import 'package:fleet_tracker/core/error/failures.dart';
import 'package:fleet_tracker/core/utils/time_range.dart';
import 'package:fleet_tracker/features/geofence/domain/entities/geofence.dart';
import 'package:fleet_tracker/features/geofence/domain/entities/geofence_event.dart';
import 'package:fleet_tracker/features/geofence/domain/repositories/geofence_repository.dart';
import 'package:fpdart/fpdart.dart';

/// In-memory zones and events for widget tests, so they need no SQLite and
/// leave no database timers behind. Drift itself is covered by
/// geofence_repository_test.dart.
class FakeGeofenceRepository implements GeofenceRepository {
  FakeGeofenceRepository([List<Geofence> zones = const []])
    : _zones = {for (final z in zones) z.id: z};

  final Map<String, Geofence> _zones;
  final List<GeofenceEvent> events = [];
  final _changes = StreamController<void>.broadcast();

  /// When set, every save fails with this.
  Failure? saveFailure;

  List<Geofence> get zones =>
      _zones.values.toList()..sort((a, b) => a.name.compareTo(b.name));

  @override
  Stream<Either<Failure, List<Geofence>>> watchGeofences() async* {
    yield Right(zones);
    await for (final _ in _changes.stream) {
      yield Right(zones);
    }
  }

  @override
  Future<Either<Failure, Unit>> saveGeofence(Geofence geofence) async {
    if (saveFailure case final f?) return Left(f);
    _zones[geofence.id] = geofence;
    _changes.add(null);
    return const Right(unit);
  }

  @override
  Future<Either<Failure, Unit>> deleteGeofence(String id) async {
    _zones.remove(id);
    events.removeWhere((e) => e.geofenceId == id);
    _changes.add(null);
    return const Right(unit);
  }

  @override
  Future<Either<Failure, Unit>> saveEvents(List<GeofenceEvent> batch) async {
    events.addAll(batch.where((e) => !events.contains(e)));
    return const Right(unit);
  }

  @override
  Future<Either<Failure, List<GeofenceEvent>>> getEvents(
    TimeRange range, {
    String? geofenceId,
    String? vehicleId,
  }) async => Right([
    for (final e in events)
      if (!e.at.isBefore(range.start) &&
          !e.at.isAfter(range.end) &&
          (geofenceId == null || e.geofenceId == geofenceId) &&
          (vehicleId == null || e.vehicleId == vehicleId))
        e,
  ]);
}
