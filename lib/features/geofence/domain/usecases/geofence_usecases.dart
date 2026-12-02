import 'package:fpdart/fpdart.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/geo.dart';
import '../../../../core/utils/time_range.dart';
import '../entities/geofence.dart';
import '../entities/geofence_event.dart';
import '../repositories/geofence_repository.dart';

class WatchGeofences {
  const WatchGeofences(this._repository);
  final GeofenceRepository _repository;

  Stream<Either<Failure, List<Geofence>>> call() =>
      _repository.watchGeofences();
}

/// Validates a zone before storing it. The form shows the same issues, but
/// the rules live here so every caller is held to them.
class SaveGeofence {
  const SaveGeofence(this._repository);
  final GeofenceRepository _repository;

  Future<Either<Failure, Unit>> call(Geofence geofence) async {
    final issue = validate(geofence);
    if (issue != null) return Left(ValidationFailure(issue));
    return _repository.saveGeofence(geofence);
  }

  static ValidationIssue? validate(Geofence geofence) {
    if (geofence.name.trim().isEmpty) return ValidationIssue.emptyGeofenceName;
    return switch (geofence) {
      CircleGeofence(:final radiusMeters)
          when radiusMeters < AppConstants.minGeofenceRadiusMeters ||
              radiusMeters > AppConstants.maxGeofenceRadiusMeters =>
        ValidationIssue.geofenceRadiusOutOfRange,
      PolygonGeofence(:final vertices) when vertices.toSet().length < 3 =>
        ValidationIssue.polygonTooFewVertices,
      PolygonGeofence(:final vertices) when selfIntersects(vertices) =>
        ValidationIssue.polygonSelfIntersecting,
      _ => null,
    };
  }

  /// Whether any two edges of the closed ring touch or cross, other than
  /// neighbours meeting at their shared vertex.
  ///
  /// Works directly on degrees: an equirectangular projection only scales
  /// the axes, which does not change whether segments intersect. O(n²) is
  /// fine for hand-drawn zones of a few dozen points.
  static bool selfIntersects(List<GeoPoint> ring) {
    final n = ring.length;
    for (var i = 0; i < n; i++) {
      final a = ring[i];
      final b = ring[(i + 1) % n];
      for (var j = i + 1; j < n; j++) {
        final c = ring[j];
        final d = ring[(j + 1) % n];
        final adjacent = j == i + 1 || (i == 0 && j == n - 1);
        if (adjacent) {
          // Neighbours share one vertex; they only overlap if the ring
          // doubles back on itself along a straight line.
          final (p, q, r) = j == i + 1 ? (a, b, d) : (c, a, b);
          if (_orient(p, q, r) == 0 && _dot(p, q, r) < 0) return true;
        } else if (_segmentsTouch(a, b, c, d)) {
          return true;
        }
      }
    }
    return false;
  }
}

class DeleteGeofence {
  const DeleteGeofence(this._repository);
  final GeofenceRepository _repository;

  Future<Either<Failure, Unit>> call(String id) =>
      _repository.deleteGeofence(id);
}

class RecordGeofenceEvents {
  const RecordGeofenceEvents(this._repository);
  final GeofenceRepository _repository;

  Future<Either<Failure, Unit>> call(List<GeofenceEvent> events) async =>
      events.isEmpty ? const Right(unit) : _repository.saveEvents(events);
}

/// Loads the enter/exit log, with the same range limits as route history.
class GetGeofenceEvents {
  const GetGeofenceEvents(
    this._repository, {
    Duration maxRange = AppConstants.maxHistoryRange,
  }) : _maxRange = maxRange;

  final GeofenceRepository _repository;
  final Duration _maxRange;

  Future<Either<Failure, List<GeofenceEvent>>> call(
    TimeRange range, {
    String? geofenceId,
    String? vehicleId,
  }) async {
    if (!range.end.isAfter(range.start)) {
      return const Left(ValidationFailure(ValidationIssue.invalidTimeRange));
    }
    if (range.duration > _maxRange) {
      return const Left(ValidationFailure(ValidationIssue.timeRangeTooLong));
    }
    return _repository.getEvents(
      range,
      geofenceId: geofenceId,
      vehicleId: vehicleId,
    );
  }
}

/// Sign of the cross product (q - p) x (r - p): >0 left turn, <0 right, 0
/// collinear.
int _orient(GeoPoint p, GeoPoint q, GeoPoint r) {
  final v =
      (q.longitude - p.longitude) * (r.latitude - p.latitude) -
      (q.latitude - p.latitude) * (r.longitude - p.longitude);
  return v.sign.toInt();
}

/// Dot product of (q - p) and (r - q).
double _dot(GeoPoint p, GeoPoint q, GeoPoint r) =>
    (q.longitude - p.longitude) * (r.longitude - q.longitude) +
    (q.latitude - p.latitude) * (r.latitude - q.latitude);

bool _onSegment(GeoPoint p, GeoPoint q, GeoPoint r) =>
    r.longitude <= (p.longitude > q.longitude ? p.longitude : q.longitude) &&
    r.longitude >= (p.longitude < q.longitude ? p.longitude : q.longitude) &&
    r.latitude <= (p.latitude > q.latitude ? p.latitude : q.latitude) &&
    r.latitude >= (p.latitude < q.latitude ? p.latitude : q.latitude);

bool _segmentsTouch(GeoPoint a, GeoPoint b, GeoPoint c, GeoPoint d) {
  final o1 = _orient(a, b, c);
  final o2 = _orient(a, b, d);
  final o3 = _orient(c, d, a);
  final o4 = _orient(c, d, b);
  if (o1 != o2 && o3 != o4) return true;
  return (o1 == 0 && _onSegment(a, b, c)) ||
      (o2 == 0 && _onSegment(a, b, d)) ||
      (o3 == 0 && _onSegment(c, d, a)) ||
      (o4 == 0 && _onSegment(c, d, b));
}
