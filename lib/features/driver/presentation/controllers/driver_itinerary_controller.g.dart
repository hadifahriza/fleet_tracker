// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'driver_itinerary_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The shift's destinations and the route to the next one.
///
/// - Loads the list stored on the phone, then refreshes the assigned stops
///   from the server (or the simulator).
/// - Follows driver mode's position: a destination within
///   `driverArrivalRadiusMeters` is marked arrived, and the route to the
///   next one is planned again when the next destination changes or the
///   driver has moved away from where it was planned.

@ProviderFor(DriverItinerary)
final driverItineraryProvider = DriverItineraryProvider._();

/// The shift's destinations and the route to the next one.
///
/// - Loads the list stored on the phone, then refreshes the assigned stops
///   from the server (or the simulator).
/// - Follows driver mode's position: a destination within
///   `driverArrivalRadiusMeters` is marked arrived, and the route to the
///   next one is planned again when the next destination changes or the
///   driver has moved away from where it was planned.
final class DriverItineraryProvider
    extends $NotifierProvider<DriverItinerary, ItineraryState> {
  /// The shift's destinations and the route to the next one.
  ///
  /// - Loads the list stored on the phone, then refreshes the assigned stops
  ///   from the server (or the simulator).
  /// - Follows driver mode's position: a destination within
  ///   `driverArrivalRadiusMeters` is marked arrived, and the route to the
  ///   next one is planned again when the next destination changes or the
  ///   driver has moved away from where it was planned.
  DriverItineraryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'driverItineraryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$driverItineraryHash();

  @$internal
  @override
  DriverItinerary create() => DriverItinerary();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ItineraryState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ItineraryState>(value),
    );
  }
}

String _$driverItineraryHash() => r'44a928035f9f0dc0a87a9ac797b79bdc91384c10';

/// The shift's destinations and the route to the next one.
///
/// - Loads the list stored on the phone, then refreshes the assigned stops
///   from the server (or the simulator).
/// - Follows driver mode's position: a destination within
///   `driverArrivalRadiusMeters` is marked arrived, and the route to the
///   next one is planned again when the next destination changes or the
///   driver has moved away from where it was planned.

abstract class _$DriverItinerary extends $Notifier<ItineraryState> {
  ItineraryState build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<ItineraryState, ItineraryState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<ItineraryState, ItineraryState>,
              ItineraryState,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}
