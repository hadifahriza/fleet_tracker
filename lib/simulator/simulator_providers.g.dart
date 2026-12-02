// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'simulator_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The running simulator, or null when the Settings toggle is off.
/// Rebuilt (fresh fleet) whenever the vehicle count changes.

@ProviderFor(fleetSimulator)
final fleetSimulatorProvider = FleetSimulatorProvider._();

/// The running simulator, or null when the Settings toggle is off.
/// Rebuilt (fresh fleet) whenever the vehicle count changes.

final class FleetSimulatorProvider
    extends
        $FunctionalProvider<FleetSimulator?, FleetSimulator?, FleetSimulator?>
    with $Provider<FleetSimulator?> {
  /// The running simulator, or null when the Settings toggle is off.
  /// Rebuilt (fresh fleet) whenever the vehicle count changes.
  FleetSimulatorProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'fleetSimulatorProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$fleetSimulatorHash();

  @$internal
  @override
  $ProviderElement<FleetSimulator?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  FleetSimulator? create(Ref ref) {
    return fleetSimulator(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(FleetSimulator? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<FleetSimulator?>(value),
    );
  }
}

String _$fleetSimulatorHash() => r'5dd1e26501681c431488a54490307729ca663437';
