import 'dart:convert';

import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/utils/geo.dart';
import '../../domain/entities/geofence.dart';
import '../../domain/entities/geofence_event.dart';

const _circle = 'circle';
const _polygon = 'polygon';

/// Row -> entity. Returns null for a row that cannot describe a valid zone
/// (unknown shape, missing columns, broken JSON), so one corrupt row hides
/// that zone instead of breaking the whole list.
Geofence? geofenceFromRow(GeofenceRow row) {
  try {
    switch (row.shape) {
      case _circle:
        final lat = row.centerLatitude;
        final lng = row.centerLongitude;
        final radius = row.radiusMeters;
        if (lat == null || lng == null || radius == null || radius <= 0) {
          return null;
        }
        return CircleGeofence(
          id: row.id,
          name: row.name,
          center: GeoPoint(lat, lng),
          radiusMeters: radius,
        );
      case _polygon:
        final raw = jsonDecode(row.verticesJson ?? '') as List<dynamic>;
        final vertices = [
          for (final v in raw.cast<List<dynamic>>())
            GeoPoint((v[0] as num).toDouble(), (v[1] as num).toDouble()),
        ];
        if (vertices.length < 3) return null;
        return PolygonGeofence(id: row.id, name: row.name, vertices: vertices);
      default:
        return null;
    }
  } on Object {
    return null;
  }
}

GeofencesCompanion geofenceToCompanion(Geofence geofence) => switch (geofence) {
  CircleGeofence(:final center, :final radiusMeters) =>
    GeofencesCompanion.insert(
      id: geofence.id,
      name: geofence.name,
      shape: _circle,
      centerLatitude: Value(center.latitude),
      centerLongitude: Value(center.longitude),
      radiusMeters: Value(radiusMeters),
    ),
  PolygonGeofence(:final vertices) => GeofencesCompanion.insert(
    id: geofence.id,
    name: geofence.name,
    shape: _polygon,
    verticesJson: Value(
      jsonEncode([
        for (final v in vertices) [v.latitude, v.longitude],
      ]),
    ),
  ),
};

GeofenceEvent? geofenceEventFromRow(GeofenceEventRow row) {
  final transition = GeofenceTransition.values.asNameMap()[row.transition];
  if (transition == null) return null;
  return GeofenceEvent(
    geofenceId: row.geofenceId,
    vehicleId: row.vehicleId,
    transition: transition,
    at: row.recordedAt,
    point: GeoPoint(row.latitude, row.longitude),
  );
}

GeofenceEventsCompanion geofenceEventToCompanion(GeofenceEvent event) =>
    GeofenceEventsCompanion.insert(
      geofenceId: event.geofenceId,
      vehicleId: event.vehicleId,
      transition: event.transition.name,
      recordedAt: event.at,
      latitude: event.point.latitude,
      longitude: event.point.longitude,
    );
