// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dispatch_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(stopAssignmentRepository)
final stopAssignmentRepositoryProvider = StopAssignmentRepositoryProvider._();

final class StopAssignmentRepositoryProvider
    extends
        $FunctionalProvider<
          StopAssignmentRepository,
          StopAssignmentRepository,
          StopAssignmentRepository
        >
    with $Provider<StopAssignmentRepository> {
  StopAssignmentRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'stopAssignmentRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$stopAssignmentRepositoryHash();

  @$internal
  @override
  $ProviderElement<StopAssignmentRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  StopAssignmentRepository create(Ref ref) {
    return stopAssignmentRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(StopAssignmentRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<StopAssignmentRepository>(value),
    );
  }
}

String _$stopAssignmentRepositoryHash() =>
    r'ba76afda6a70500905ad67f06ff7471295a87682';

@ProviderFor(getAssignedStopsUseCase)
final getAssignedStopsUseCaseProvider = GetAssignedStopsUseCaseProvider._();

final class GetAssignedStopsUseCaseProvider
    extends
        $FunctionalProvider<
          GetAssignedStops,
          GetAssignedStops,
          GetAssignedStops
        >
    with $Provider<GetAssignedStops> {
  GetAssignedStopsUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'getAssignedStopsUseCaseProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$getAssignedStopsUseCaseHash();

  @$internal
  @override
  $ProviderElement<GetAssignedStops> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  GetAssignedStops create(Ref ref) {
    return getAssignedStopsUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GetAssignedStops value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GetAssignedStops>(value),
    );
  }
}

String _$getAssignedStopsUseCaseHash() =>
    r'f06b6ed1ca647b4098e89dbfea8e5bcfd94ec9b8';

@ProviderFor(saveAssignedStopsUseCase)
final saveAssignedStopsUseCaseProvider = SaveAssignedStopsUseCaseProvider._();

final class SaveAssignedStopsUseCaseProvider
    extends
        $FunctionalProvider<
          SaveAssignedStops,
          SaveAssignedStops,
          SaveAssignedStops
        >
    with $Provider<SaveAssignedStops> {
  SaveAssignedStopsUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'saveAssignedStopsUseCaseProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$saveAssignedStopsUseCaseHash();

  @$internal
  @override
  $ProviderElement<SaveAssignedStops> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  SaveAssignedStops create(Ref ref) {
    return saveAssignedStopsUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SaveAssignedStops value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SaveAssignedStops>(value),
    );
  }
}

String _$saveAssignedStopsUseCaseHash() =>
    r'4c6ae75294c25ed311a00433436169037e535af0';
