import '../../../../core/constants/app_constants.dart';
import '../../../tracking/domain/entities/vehicle_position.dart';
import '../entities/geofence.dart';
import '../entities/geofence_event.dart';

/// Which vehicles are inside which zones, and the newest sample seen per
/// vehicle. Immutable; each detection run returns a new one, so the live
/// stream can carry it from batch to batch.
class GeofenceOccupancy {
  const GeofenceOccupancy._(this._inside, this._lastSeen);

  static const empty = GeofenceOccupancy._({}, {});

  final Map<(String vehicleId, String geofenceId), bool> _inside;
  final Map<String, DateTime> _lastSeen;

  /// Null until the vehicle has been seen while the zone existed.
  bool? isInside(String vehicleId, String geofenceId) =>
      _inside[(vehicleId, geofenceId)];

  /// Ids of the zones [vehicleId] is currently inside.
  Set<String> zonesOf(String vehicleId) => {
    for (final MapEntry(key: (v, g), :value) in _inside.entries)
      if (v == vehicleId && value) g,
  };
}

class GeofenceDetection {
  const GeofenceDetection({required this.events, required this.occupancy});

  /// In the order the samples were processed.
  final List<GeofenceEvent> events;
  final GeofenceOccupancy occupancy;
}

/// Turns GPS samples into enter/exit events (feature F5).
///
/// Rules:
///
/// 1. **One event per transition.** Each (vehicle, zone) pair is a two-state
///    machine; an event fires only when the state flips.
/// 2. **Hysteresis.** A vehicle enters when a sample is strictly inside the
///    zone, but only exits once a sample is more than [hysteresisMeters]
///    outside it. GPS jitter around the edge therefore cannot produce a
///    burst of enter/exit pairs.
/// 3. **No event on first sight.** The first sample of a vehicle for a zone
///    only records where it is. A vehicle already parked in the depot when
///    tracking starts (or when the zone is drawn) has not "entered" it.
/// 4. **Stale samples are ignored.** A sample not newer than the last one
///    seen for that vehicle (a duplicate or a late WebSocket delivery) is
///    skipped, so replays cannot fire events twice.
///
/// Samples for several vehicles may be interleaved; each vehicle's own
/// samples must be in time order. Zones missing from [geofences] are dropped
/// from the returned occupancy.
class DetectGeofenceTransitions {
  const DetectGeofenceTransitions({
    this.hysteresisMeters = AppConstants.geofenceHysteresisMeters,
  }) : assert(hysteresisMeters >= 0);

  final double hysteresisMeters;

  GeofenceDetection call(
    List<Geofence> geofences,
    List<VehiclePosition> positions, {
    GeofenceOccupancy previous = GeofenceOccupancy.empty,
  }) {
    final zoneIds = {for (final g in geofences) g.id};
    final inside = {
      for (final e in previous._inside.entries)
        if (zoneIds.contains(e.key.$2)) e.key: e.value,
    };
    final lastSeen = {...previous._lastSeen};
    final events = <GeofenceEvent>[];

    for (final p in positions) {
      final seen = lastSeen[p.vehicleId];
      if (seen != null && !p.recordedAt.isAfter(seen)) continue;
      lastSeen[p.vehicleId] = p.recordedAt;

      for (final zone in geofences) {
        final key = (p.vehicleId, zone.id);
        final was = inside[key];
        final now = was == true
            ? zone.contains(p.point, marginMeters: hysteresisMeters)
            : zone.contains(p.point);
        inside[key] = now;
        if (was == null || was == now) continue;
        events.add(
          GeofenceEvent(
            geofenceId: zone.id,
            vehicleId: p.vehicleId,
            transition: now
                ? GeofenceTransition.enter
                : GeofenceTransition.exit,
            at: p.recordedAt,
            point: p.point,
          ),
        );
      }
    }

    return GeofenceDetection(
      events: events,
      occupancy: GeofenceOccupancy._(inside, lastSeen),
    );
  }
}
