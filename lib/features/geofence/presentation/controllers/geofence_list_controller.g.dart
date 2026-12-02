// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'geofence_list_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// All zones, kept up to date by the database. Failures surface as
/// `AsyncError` whose error is a domain `Failure`.

@ProviderFor(geofenceList)
final geofenceListProvider = GeofenceListProvider._();

/// All zones, kept up to date by the database. Failures surface as
/// `AsyncError` whose error is a domain `Failure`.

final class GeofenceListProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Geofence>>,
          List<Geofence>,
          Stream<List<Geofence>>
        >
    with $FutureModifier<List<Geofence>>, $StreamProvider<List<Geofence>> {
  /// All zones, kept up to date by the database. Failures surface as
  /// `AsyncError` whose error is a domain `Failure`.
  GeofenceListProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'geofenceListProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$geofenceListHash();

  @$internal
  @override
  $StreamProviderElement<List<Geofence>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<Geofence>> create(Ref ref) {
    return geofenceList(ref);
  }
}

String _$geofenceListHash() => r'335ea404ed18420249958f86397ef72bbf28f1fe';

/// One zone by id, or null once the list has loaded and it is not there.

@ProviderFor(geofenceById)
final geofenceByIdProvider = GeofenceByIdFamily._();

/// One zone by id, or null once the list has loaded and it is not there.

final class GeofenceByIdProvider
    extends
        $FunctionalProvider<
          AsyncValue<Geofence?>,
          AsyncValue<Geofence?>,
          AsyncValue<Geofence?>
        >
    with $Provider<AsyncValue<Geofence?>> {
  /// One zone by id, or null once the list has loaded and it is not there.
  GeofenceByIdProvider._({
    required GeofenceByIdFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'geofenceByIdProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$geofenceByIdHash();

  @override
  String toString() {
    return r'geofenceByIdProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<AsyncValue<Geofence?>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AsyncValue<Geofence?> create(Ref ref) {
    final argument = this.argument as String;
    return geofenceById(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<Geofence?> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<Geofence?>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is GeofenceByIdProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$geofenceByIdHash() => r'eaf83820c4836ac55ecdfed0066335f58cbc614b';

/// One zone by id, or null once the list has loaded and it is not there.

final class GeofenceByIdFamily extends $Family
    with $FunctionalFamilyOverride<AsyncValue<Geofence?>, String> {
  GeofenceByIdFamily._()
    : super(
        retry: null,
        name: r'geofenceByIdProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// One zone by id, or null once the list has loaded and it is not there.

  GeofenceByIdProvider call(String id) =>
      GeofenceByIdProvider._(argument: id, from: this);

  @override
  String toString() => r'geofenceByIdProvider';
}

/// Today's enter/exit log, newest first. Reloads whenever the live monitor
/// records new events.

@ProviderFor(todayGeofenceEvents)
final todayGeofenceEventsProvider = TodayGeofenceEventsProvider._();

/// Today's enter/exit log, newest first. Reloads whenever the live monitor
/// records new events.

final class TodayGeofenceEventsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<GeofenceEvent>>,
          List<GeofenceEvent>,
          FutureOr<List<GeofenceEvent>>
        >
    with
        $FutureModifier<List<GeofenceEvent>>,
        $FutureProvider<List<GeofenceEvent>> {
  /// Today's enter/exit log, newest first. Reloads whenever the live monitor
  /// records new events.
  TodayGeofenceEventsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'todayGeofenceEventsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$todayGeofenceEventsHash();

  @$internal
  @override
  $FutureProviderElement<List<GeofenceEvent>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<GeofenceEvent>> create(Ref ref) {
    return todayGeofenceEvents(ref);
  }
}

String _$todayGeofenceEventsHash() =>
    r'93564b801f62661639b8ce85b693f623f9b41002';
