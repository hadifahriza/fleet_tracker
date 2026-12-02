// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'geofence_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// New zone ids. Overridden in tests for predictable ids.

@ProviderFor(geofenceIdGenerator)
final geofenceIdGeneratorProvider = GeofenceIdGeneratorProvider._();

/// New zone ids. Overridden in tests for predictable ids.

final class GeofenceIdGeneratorProvider
    extends $FunctionalProvider<IdGenerator, IdGenerator, IdGenerator>
    with $Provider<IdGenerator> {
  /// New zone ids. Overridden in tests for predictable ids.
  GeofenceIdGeneratorProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'geofenceIdGeneratorProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$geofenceIdGeneratorHash();

  @$internal
  @override
  $ProviderElement<IdGenerator> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  IdGenerator create(Ref ref) {
    return geofenceIdGenerator(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(IdGenerator value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<IdGenerator>(value),
    );
  }
}

String _$geofenceIdGeneratorHash() =>
    r'0a0a73c679e826823788b82f5e8411130d8aa918';

@ProviderFor(geofenceRepository)
final geofenceRepositoryProvider = GeofenceRepositoryProvider._();

final class GeofenceRepositoryProvider
    extends
        $FunctionalProvider<
          GeofenceRepository,
          GeofenceRepository,
          GeofenceRepository
        >
    with $Provider<GeofenceRepository> {
  GeofenceRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'geofenceRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$geofenceRepositoryHash();

  @$internal
  @override
  $ProviderElement<GeofenceRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  GeofenceRepository create(Ref ref) {
    return geofenceRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GeofenceRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GeofenceRepository>(value),
    );
  }
}

String _$geofenceRepositoryHash() =>
    r'49503dac99b52d3a36a771880988ec6ac022353e';

@ProviderFor(watchGeofencesUseCase)
final watchGeofencesUseCaseProvider = WatchGeofencesUseCaseProvider._();

final class WatchGeofencesUseCaseProvider
    extends $FunctionalProvider<WatchGeofences, WatchGeofences, WatchGeofences>
    with $Provider<WatchGeofences> {
  WatchGeofencesUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'watchGeofencesUseCaseProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$watchGeofencesUseCaseHash();

  @$internal
  @override
  $ProviderElement<WatchGeofences> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  WatchGeofences create(Ref ref) {
    return watchGeofencesUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(WatchGeofences value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<WatchGeofences>(value),
    );
  }
}

String _$watchGeofencesUseCaseHash() =>
    r'8e7b86dc01c7bd223c7dae58e134a30df2a21646';

@ProviderFor(saveGeofenceUseCase)
final saveGeofenceUseCaseProvider = SaveGeofenceUseCaseProvider._();

final class SaveGeofenceUseCaseProvider
    extends $FunctionalProvider<SaveGeofence, SaveGeofence, SaveGeofence>
    with $Provider<SaveGeofence> {
  SaveGeofenceUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'saveGeofenceUseCaseProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$saveGeofenceUseCaseHash();

  @$internal
  @override
  $ProviderElement<SaveGeofence> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SaveGeofence create(Ref ref) {
    return saveGeofenceUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SaveGeofence value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SaveGeofence>(value),
    );
  }
}

String _$saveGeofenceUseCaseHash() =>
    r'c545ebe9f32dd9b9967aba590ef583e094bb04e6';

@ProviderFor(deleteGeofenceUseCase)
final deleteGeofenceUseCaseProvider = DeleteGeofenceUseCaseProvider._();

final class DeleteGeofenceUseCaseProvider
    extends $FunctionalProvider<DeleteGeofence, DeleteGeofence, DeleteGeofence>
    with $Provider<DeleteGeofence> {
  DeleteGeofenceUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'deleteGeofenceUseCaseProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$deleteGeofenceUseCaseHash();

  @$internal
  @override
  $ProviderElement<DeleteGeofence> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  DeleteGeofence create(Ref ref) {
    return deleteGeofenceUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DeleteGeofence value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DeleteGeofence>(value),
    );
  }
}

String _$deleteGeofenceUseCaseHash() =>
    r'abc874ad4204db13799ad4aa956e918bb2fdbb2f';

@ProviderFor(recordGeofenceEventsUseCase)
final recordGeofenceEventsUseCaseProvider =
    RecordGeofenceEventsUseCaseProvider._();

final class RecordGeofenceEventsUseCaseProvider
    extends
        $FunctionalProvider<
          RecordGeofenceEvents,
          RecordGeofenceEvents,
          RecordGeofenceEvents
        >
    with $Provider<RecordGeofenceEvents> {
  RecordGeofenceEventsUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'recordGeofenceEventsUseCaseProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$recordGeofenceEventsUseCaseHash();

  @$internal
  @override
  $ProviderElement<RecordGeofenceEvents> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  RecordGeofenceEvents create(Ref ref) {
    return recordGeofenceEventsUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RecordGeofenceEvents value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RecordGeofenceEvents>(value),
    );
  }
}

String _$recordGeofenceEventsUseCaseHash() =>
    r'3245617269269a21798939599796fb2be7a63b7f';

@ProviderFor(getGeofenceEventsUseCase)
final getGeofenceEventsUseCaseProvider = GetGeofenceEventsUseCaseProvider._();

final class GetGeofenceEventsUseCaseProvider
    extends
        $FunctionalProvider<
          GetGeofenceEvents,
          GetGeofenceEvents,
          GetGeofenceEvents
        >
    with $Provider<GetGeofenceEvents> {
  GetGeofenceEventsUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'getGeofenceEventsUseCaseProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$getGeofenceEventsUseCaseHash();

  @$internal
  @override
  $ProviderElement<GetGeofenceEvents> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  GetGeofenceEvents create(Ref ref) {
    return getGeofenceEventsUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GetGeofenceEvents value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GetGeofenceEvents>(value),
    );
  }
}

String _$getGeofenceEventsUseCaseHash() =>
    r'b58b4c2fceef0f1428753f5ce6821c8ff7550cdb';

@ProviderFor(detectGeofenceTransitionsUseCase)
final detectGeofenceTransitionsUseCaseProvider =
    DetectGeofenceTransitionsUseCaseProvider._();

final class DetectGeofenceTransitionsUseCaseProvider
    extends
        $FunctionalProvider<
          DetectGeofenceTransitions,
          DetectGeofenceTransitions,
          DetectGeofenceTransitions
        >
    with $Provider<DetectGeofenceTransitions> {
  DetectGeofenceTransitionsUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'detectGeofenceTransitionsUseCaseProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$detectGeofenceTransitionsUseCaseHash();

  @$internal
  @override
  $ProviderElement<DetectGeofenceTransitions> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  DetectGeofenceTransitions create(Ref ref) {
    return detectGeofenceTransitionsUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DetectGeofenceTransitions value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DetectGeofenceTransitions>(value),
    );
  }
}

String _$detectGeofenceTransitionsUseCaseHash() =>
    r'887f6b5f2a521c536f31e39cb070c1e057893fc8';
