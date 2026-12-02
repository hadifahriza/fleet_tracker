// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'vehicle_names.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Vehicle id -> display name, for screens that only hold ids (such as the
/// geofence log). Empty while the registry loads or if it fails; callers fall
/// back to the id.

@ProviderFor(vehicleNames)
final vehicleNamesProvider = VehicleNamesProvider._();

/// Vehicle id -> display name, for screens that only hold ids (such as the
/// geofence log). Empty while the registry loads or if it fails; callers fall
/// back to the id.

final class VehicleNamesProvider
    extends
        $FunctionalProvider<
          Map<String, String>,
          Map<String, String>,
          Map<String, String>
        >
    with $Provider<Map<String, String>> {
  /// Vehicle id -> display name, for screens that only hold ids (such as the
  /// geofence log). Empty while the registry loads or if it fails; callers fall
  /// back to the id.
  VehicleNamesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'vehicleNamesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$vehicleNamesHash();

  @$internal
  @override
  $ProviderElement<Map<String, String>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  Map<String, String> create(Ref ref) {
    return vehicleNames(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Map<String, String> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Map<String, String>>(value),
    );
  }
}

String _$vehicleNamesHash() => r'0db446b0ee4d6659e851343a32bd9b39a9d839b2';
