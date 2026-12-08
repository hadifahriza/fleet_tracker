// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'device_location_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Current permission state, for the Settings tile.

@ProviderFor(locationAccess)
final locationAccessProvider = LocationAccessProvider._();

/// Current permission state, for the Settings tile.

final class LocationAccessProvider
    extends
        $FunctionalProvider<
          AsyncValue<LocationAccess>,
          LocationAccess,
          FutureOr<LocationAccess>
        >
    with $FutureModifier<LocationAccess>, $FutureProvider<LocationAccess> {
  /// Current permission state, for the Settings tile.
  LocationAccessProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'locationAccessProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$locationAccessHash();

  @$internal
  @override
  $FutureProviderElement<LocationAccess> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<LocationAccess> create(Ref ref) {
    return locationAccess(ref);
  }
}

String _$locationAccessHash() => r'4234f68e267302bf4ad2a55cdd3ae2e70865ce11';

/// This device's last located position (the blue dot), null until located.
///
/// Kept alive: its actions wait on the user (the OS prompt, the system
/// settings) and then refresh [locationAccessProvider]. Screens such as the
/// driver's Settings only read it without listening, so an auto-disposed
/// controller was gone by the time the user came back, and using its ref
/// threw. It holds one point, so staying alive costs nothing.

@ProviderFor(DeviceLocationController)
final deviceLocationControllerProvider = DeviceLocationControllerProvider._();

/// This device's last located position (the blue dot), null until located.
///
/// Kept alive: its actions wait on the user (the OS prompt, the system
/// settings) and then refresh [locationAccessProvider]. Screens such as the
/// driver's Settings only read it without listening, so an auto-disposed
/// controller was gone by the time the user came back, and using its ref
/// threw. It holds one point, so staying alive costs nothing.
final class DeviceLocationControllerProvider
    extends $NotifierProvider<DeviceLocationController, GeoPoint?> {
  /// This device's last located position (the blue dot), null until located.
  ///
  /// Kept alive: its actions wait on the user (the OS prompt, the system
  /// settings) and then refresh [locationAccessProvider]. Screens such as the
  /// driver's Settings only read it without listening, so an auto-disposed
  /// controller was gone by the time the user came back, and using its ref
  /// threw. It holds one point, so staying alive costs nothing.
  DeviceLocationControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'deviceLocationControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$deviceLocationControllerHash();

  @$internal
  @override
  DeviceLocationController create() => DeviceLocationController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GeoPoint? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GeoPoint?>(value),
    );
  }
}

String _$deviceLocationControllerHash() =>
    r'e38f3e02f9d6cc36ab315365ad1d64d2f2e4ce9f';

/// This device's last located position (the blue dot), null until located.
///
/// Kept alive: its actions wait on the user (the OS prompt, the system
/// settings) and then refresh [locationAccessProvider]. Screens such as the
/// driver's Settings only read it without listening, so an auto-disposed
/// controller was gone by the time the user came back, and using its ref
/// threw. It holds one point, so staying alive costs nothing.

abstract class _$DeviceLocationController extends $Notifier<GeoPoint?> {
  GeoPoint? build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<GeoPoint?, GeoPoint?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<GeoPoint?, GeoPoint?>,
              GeoPoint?,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}
