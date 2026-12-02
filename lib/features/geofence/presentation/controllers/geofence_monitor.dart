import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../tracking/domain/entities/live_vehicle.dart';
import '../../../tracking/presentation/controllers/live_fleet_controller.dart';
import '../../domain/entities/geofence.dart';
import '../../domain/entities/geofence_event.dart';
import '../../domain/usecases/detect_geofence_transitions.dart';
import '../../geofence_providers.dart';
import 'geofence_list_controller.dart';

part 'geofence_monitor.g.dart';

/// Runs enter/exit detection on the live fleet and stores what it finds
/// (F5). State is the latest batch of events, for the map to announce.
///
/// It reuses the live map's stream instead of opening a second connection,
/// so detection runs while the map is alive, which is the whole signed-in
/// session (tabs keep their state). Each snapshot carries the newest sample
/// per vehicle; the detector skips samples it has already seen.
///
/// Occupancy lives in memory. After an app restart the first sample of each
/// vehicle only re-establishes where it is (no event), as documented in
/// [DetectGeofenceTransitions].
@riverpod
class GeofenceMonitor extends _$GeofenceMonitor {
  GeofenceOccupancy _occupancy = GeofenceOccupancy.empty;
  List<Geofence>? _zones;
  List<LiveVehicle>? _pending;

  @override
  List<GeofenceEvent> build() {
    ref
      ..listen(geofenceListProvider, (_, next) {
        _zones = next.value ?? _zones;
        // A snapshot that arrived before the zones did is processed now.
        final pending = _pending;
        if (_zones != null && pending != null) {
          _pending = null;
          _process(pending);
        }
      }, fireImmediately: true)
      ..listen(liveFleetProvider, (_, next) {
        if (next.value case final fleet?) _process(fleet);
      }, fireImmediately: true);
    return const [];
  }

  Future<void> _process(List<LiveVehicle> fleet) async {
    final zones = _zones;
    if (zones == null) {
      _pending = fleet;
      return;
    }
    final detection = ref.read(detectGeofenceTransitionsUseCaseProvider)(
      zones,
      [for (final v in fleet) v.position],
      previous: _occupancy,
    );
    _occupancy = detection.occupancy;
    if (detection.events.isEmpty) return;
    // Best effort: a failed write must not stop live detection. The events
    // are still announced on the map.
    await ref.read(recordGeofenceEventsUseCaseProvider)(detection.events);
    if (ref.mounted) state = detection.events;
  }
}
