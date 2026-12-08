// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'driver_mode_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Runs driver mode: records GPS while on shift and sends the queue.
///
/// Watched by the signed-in shell, so it runs exactly while someone is
/// signed in, whichever tab is open. Signing out disposes it: GPS and
/// uploads stop, but the shift stays saved and resumes at the next sign-in
/// (ADR-004: "send only while signed in and on shift").
///
/// - Fixes are recorded one at a time, in arrival order.
/// - Every [AppConstants.driverFlushInterval] the queue is sent if it has
///   anything in it, including after the shift ended. After a failure the
///   next attempt waits for [UploadBackoff].

@ProviderFor(DriverMode)
final driverModeProvider = DriverModeProvider._();

/// Runs driver mode: records GPS while on shift and sends the queue.
///
/// Watched by the signed-in shell, so it runs exactly while someone is
/// signed in, whichever tab is open. Signing out disposes it: GPS and
/// uploads stop, but the shift stays saved and resumes at the next sign-in
/// (ADR-004: "send only while signed in and on shift").
///
/// - Fixes are recorded one at a time, in arrival order.
/// - Every [AppConstants.driverFlushInterval] the queue is sent if it has
///   anything in it, including after the shift ended. After a failure the
///   next attempt waits for [UploadBackoff].
final class DriverModeProvider
    extends $NotifierProvider<DriverMode, DriverModeState> {
  /// Runs driver mode: records GPS while on shift and sends the queue.
  ///
  /// Watched by the signed-in shell, so it runs exactly while someone is
  /// signed in, whichever tab is open. Signing out disposes it: GPS and
  /// uploads stop, but the shift stays saved and resumes at the next sign-in
  /// (ADR-004: "send only while signed in and on shift").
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

String _$driverModeHash() => r'94c89c5ee45b89513f18ea5899731fb7227f9471';

/// Runs driver mode: records GPS while on shift and sends the queue.
///
/// Watched by the signed-in shell, so it runs exactly while someone is
/// signed in, whichever tab is open. Signing out disposes it: GPS and
/// uploads stop, but the shift stays saved and resumes at the next sign-in
/// (ADR-004: "send only while signed in and on shift").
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
