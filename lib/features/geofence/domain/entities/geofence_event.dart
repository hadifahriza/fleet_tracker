import '../../../../core/utils/geo.dart';

enum GeofenceTransition { enter, exit }

/// A vehicle crossing a geofence boundary. Exactly one event is produced per
/// real crossing, however many samples the vehicle sends near the edge.
class GeofenceEvent {
  const GeofenceEvent({
    required this.geofenceId,
    required this.vehicleId,
    required this.transition,
    required this.at,
    required this.point,
  });

  final String geofenceId;
  final String vehicleId;
  final GeofenceTransition transition;

  /// Time of the first sample on the new side of the boundary.
  final DateTime at;

  /// Position of that sample.
  final GeoPoint point;

  @override
  bool operator ==(Object other) =>
      other is GeofenceEvent &&
      other.geofenceId == geofenceId &&
      other.vehicleId == vehicleId &&
      other.transition == transition &&
      other.at == at &&
      other.point == point;

  @override
  int get hashCode => Object.hash(geofenceId, vehicleId, transition, at, point);

  @override
  String toString() =>
      'GeofenceEvent(${transition.name} $geofenceId by $vehicleId at $at)';
}
