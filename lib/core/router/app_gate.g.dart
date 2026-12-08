// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_gate.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Derives the [AppGate] from the session and, for drivers, the shift.
///
/// Driver mode is watched only while a driver is signed in. So it runs
/// exactly then, whichever screen is open, and an admin never records or
/// uploads anything. Signing out disposes it: GPS and uploads stop.

@ProviderFor(appGate)
final appGateProvider = AppGateProvider._();

/// Derives the [AppGate] from the session and, for drivers, the shift.
///
/// Driver mode is watched only while a driver is signed in. So it runs
/// exactly then, whichever screen is open, and an admin never records or
/// uploads anything. Signing out disposes it: GPS and uploads stop.

final class AppGateProvider
    extends $FunctionalProvider<AppGate, AppGate, AppGate>
    with $Provider<AppGate> {
  /// Derives the [AppGate] from the session and, for drivers, the shift.
  ///
  /// Driver mode is watched only while a driver is signed in. So it runs
  /// exactly then, whichever screen is open, and an admin never records or
  /// uploads anything. Signing out disposes it: GPS and uploads stop.
  AppGateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appGateProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appGateHash();

  @$internal
  @override
  $ProviderElement<AppGate> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AppGate create(Ref ref) {
    return appGate(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AppGate value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AppGate>(value),
    );
  }
}

String _$appGateHash() => r'6be8076b03e93d6263c1d49fdd6599c02d23e663';
