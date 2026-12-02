// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'live_fleet_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Live snapshot of the whole fleet. Failures surface as `AsyncError` whose
/// error is a domain `Failure`.

@ProviderFor(liveFleet)
final liveFleetProvider = LiveFleetProvider._();

/// Live snapshot of the whole fleet. Failures surface as `AsyncError` whose
/// error is a domain `Failure`.

final class LiveFleetProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<LiveVehicle>>,
          List<LiveVehicle>,
          Stream<List<LiveVehicle>>
        >
    with
        $FutureModifier<List<LiveVehicle>>,
        $StreamProvider<List<LiveVehicle>> {
  /// Live snapshot of the whole fleet. Failures surface as `AsyncError` whose
  /// error is a domain `Failure`.
  LiveFleetProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'liveFleetProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$liveFleetHash();

  @$internal
  @override
  $StreamProviderElement<List<LiveVehicle>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<LiveVehicle>> create(Ref ref) {
    return liveFleet(ref);
  }
}

String _$liveFleetHash() => r'1dfc65acd686aab743691ef94b070a787f7b12b0';

/// Count per status for the summary bar. Separate provider so the bar only
/// rebuilds when a count actually changes.

@ProviderFor(fleetStatusCounts)
final fleetStatusCountsProvider = FleetStatusCountsProvider._();

/// Count per status for the summary bar. Separate provider so the bar only
/// rebuilds when a count actually changes.

final class FleetStatusCountsProvider
    extends
        $FunctionalProvider<
          Map<VehicleStatus, int>,
          Map<VehicleStatus, int>,
          Map<VehicleStatus, int>
        >
    with $Provider<Map<VehicleStatus, int>> {
  /// Count per status for the summary bar. Separate provider so the bar only
  /// rebuilds when a count actually changes.
  FleetStatusCountsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'fleetStatusCountsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$fleetStatusCountsHash();

  @$internal
  @override
  $ProviderElement<Map<VehicleStatus, int>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  Map<VehicleStatus, int> create(Ref ref) {
    return fleetStatusCounts(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Map<VehicleStatus, int> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Map<VehicleStatus, int>>(value),
    );
  }
}

String _$fleetStatusCountsHash() => r'ca6f9debbb03084b8834b677ec41028c8219cdc6';

/// One vehicle's live state, for the detail sheet.

@ProviderFor(liveVehicle)
final liveVehicleProvider = LiveVehicleFamily._();

/// One vehicle's live state, for the detail sheet.

final class LiveVehicleProvider
    extends $FunctionalProvider<LiveVehicle?, LiveVehicle?, LiveVehicle?>
    with $Provider<LiveVehicle?> {
  /// One vehicle's live state, for the detail sheet.
  LiveVehicleProvider._({
    required LiveVehicleFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'liveVehicleProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$liveVehicleHash();

  @override
  String toString() {
    return r'liveVehicleProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<LiveVehicle?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  LiveVehicle? create(Ref ref) {
    final argument = this.argument as String;
    return liveVehicle(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(LiveVehicle? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<LiveVehicle?>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is LiveVehicleProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$liveVehicleHash() => r'13e8035d584bd6ff578595ae246539573ad21667';

/// One vehicle's live state, for the detail sheet.

final class LiveVehicleFamily extends $Family
    with $FunctionalFamilyOverride<LiveVehicle?, String> {
  LiveVehicleFamily._()
    : super(
        retry: null,
        name: r'liveVehicleProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// One vehicle's live state, for the detail sheet.

  LiveVehicleProvider call(String vehicleId) =>
      LiveVehicleProvider._(argument: vehicleId, from: this);

  @override
  String toString() => r'liveVehicleProvider';
}
