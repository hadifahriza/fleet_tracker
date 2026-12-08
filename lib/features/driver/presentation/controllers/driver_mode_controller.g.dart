// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'driver_mode_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Runs driver mode: records GPS while on shift and sends the queue.
///
/// Watched by `appGateProvider` only while a driver is signed in, so it
/// runs exactly then, whichever screen is open, and never for an admin.
/// Signing out disposes it: GPS and uploads stop (ADR-004: "send only while
/// signed in and on shift"). A driver's sign out ends the shift first
/// (`signOutDriver`); if the session expires instead, the shift stays saved
/// and resumes at the next driver sign in.
///
/// - Fixes are recorded one at a time, in arrival order.
/// - Every [AppConstants.driverFlushInterval] the queue is sent if it has
///   anything in it, including after the shift ended. After a failure the
///   next attempt waits for [UploadBackoff].

@ProviderFor(DriverMode)
final driverModeProvider = DriverModeProvider._();

/// Runs driver mode: records GPS while on shift and sends the queue.
///
/// Watched by `appGateProvider` only while a driver is signed in, so it
/// runs exactly then, whichever screen is open, and never for an admin.
/// Signing out disposes it: GPS and uploads stop (ADR-004: "send only while
/// signed in and on shift"). A driver's sign out ends the shift first
/// (`signOutDriver`); if the session expires instead, the shift stays saved
/// and resumes at the next driver sign in.
///
/// - Fixes are recorded one at a time, in arrival order.
/// - Every [AppConstants.driverFlushInterval] the queue is sent if it has
///   anything in it, including after the shift ended. After a failure the
///   next attempt waits for [UploadBackoff].
final class DriverModeProvider
    extends $NotifierProvider<DriverMode, DriverModeState> {
  /// Runs driver mode: records GPS while on shift and sends the queue.
  ///
  /// Watched by `appGateProvider` only while a driver is signed in, so it
  /// runs exactly then, whichever screen is open, and never for an admin.
  /// Signing out disposes it: GPS and uploads stop (ADR-004: "send only while
  /// signed in and on shift"). A driver's sign out ends the shift first
  /// (`signOutDriver`); if the session expires instead, the shift stays saved
  /// and resumes at the next driver sign in.
  ///
  /// - Fixes are recorded one at a time, in arrival order.
  /// - Every [AppConstants.driverFlushInterval] the queue is sent if it has
  ///   anything in it, including after the shift ended. After a failure the
  ///   next attempt waits for [UploadBackoff].
  DriverModeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'driverModeProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$driverModeHash();

  @$internal
  @override
  DriverMode create() => DriverMode();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DriverModeState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DriverModeState>(value),
    );
  }
}

String _$driverModeHash() => r'34984492e2dc508e303a83780d46edb1d8aaa5bc';

/// Runs driver mode: records GPS while on shift and sends the queue.
///
/// Watched by `appGateProvider` only while a driver is signed in, so it
/// runs exactly then, whichever screen is open, and never for an admin.
/// Signing out disposes it: GPS and uploads stop (ADR-004: "send only while
/// signed in and on shift"). A driver's sign out ends the shift first
/// (`signOutDriver`); if the session expires instead, the shift stays saved
/// and resumes at the next driver sign in.
///
/// - Fixes are recorded one at a time, in arrival order.
/// - Every [AppConstants.driverFlushInterval] the queue is sent if it has
///   anything in it, including after the shift ended. After a failure the
///   next attempt waits for [UploadBackoff].

abstract class _$DriverMode extends $Notifier<DriverModeState> {
  DriverModeState build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<DriverModeState, DriverModeState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<DriverModeState, DriverModeState>,
              DriverModeState,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}

/// Whether this phone may send location in the background. False means
/// driver mode only sends while the app is open. Re-read after asking.

@ProviderFor(driverBackgroundAccess)
final driverBackgroundAccessProvider = DriverBackgroundAccessProvider._();

/// Whether this phone may send location in the background. False means
/// driver mode only sends while the app is open. Re-read after asking.

final class DriverBackgroundAccessProvider
    extends $FunctionalProvider<AsyncValue<bool>, bool, FutureOr<bool>>
    with $FutureModifier<bool>, $FutureProvider<bool> {
  /// Whether this phone may send location in the background. False means
  /// driver mode only sends while the app is open. Re-read after asking.
  DriverBackgroundAccessProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'driverBackgroundAccessProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$driverBackgroundAccessHash();

  @$internal
  @override
  $FutureProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<bool> create(Ref ref) {
    return driverBackgroundAccess(ref);
  }
}

String _$driverBackgroundAccessHash() =>
    r'39cb5834e504e08079a1ae144b3bcd1515846983';
