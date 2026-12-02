// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'geofence_monitor.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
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

@ProviderFor(GeofenceMonitor)
final geofenceMonitorProvider = GeofenceMonitorProvider._();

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
final class GeofenceMonitorProvider
    extends $NotifierProvider<GeofenceMonitor, List<GeofenceEvent>> {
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
  GeofenceMonitorProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'geofenceMonitorProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$geofenceMonitorHash();

  @$internal
  @override
  GeofenceMonitor create() => GeofenceMonitor();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<GeofenceEvent> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<GeofenceEvent>>(value),
    );
  }
}

String _$geofenceMonitorHash() => r'6e9e787201f566c89c09ac6abe8acf8109b2ffa7';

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

abstract class _$GeofenceMonitor extends $Notifier<List<GeofenceEvent>> {
  List<GeofenceEvent> build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<List<GeofenceEvent>, List<GeofenceEvent>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<List<GeofenceEvent>, List<GeofenceEvent>>,
              List<GeofenceEvent>,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}
