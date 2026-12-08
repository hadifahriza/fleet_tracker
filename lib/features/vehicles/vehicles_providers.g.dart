// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'vehicles_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(vehicleRemoteDataSource)
final vehicleRemoteDataSourceProvider = VehicleRemoteDataSourceProvider._();

final class VehicleRemoteDataSourceProvider
    extends
        $FunctionalProvider<
          VehicleRemoteDataSource,
          VehicleRemoteDataSource,
          VehicleRemoteDataSource
        >
    with $Provider<VehicleRemoteDataSource> {
  VehicleRemoteDataSourceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'vehicleRemoteDataSourceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$vehicleRemoteDataSourceHash();

  @$internal
  @override
  $ProviderElement<VehicleRemoteDataSource> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  VehicleRemoteDataSource create(Ref ref) {
    return vehicleRemoteDataSource(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(VehicleRemoteDataSource value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<VehicleRemoteDataSource>(value),
    );
  }
}

String _$vehicleRemoteDataSourceHash() =>
    r'72f0d2f3422ac0fb0e49e60f9a7100699b4c49b4';

@ProviderFor(vehicleRepository)
final vehicleRepositoryProvider = VehicleRepositoryProvider._();

final class VehicleRepositoryProvider
    extends
        $FunctionalProvider<
          VehicleRepository,
          VehicleRepository,
          VehicleRepository
        >
    with $Provider<VehicleRepository> {
  VehicleRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'vehicleRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$vehicleRepositoryHash();

  @$internal
  @override
  $ProviderElement<VehicleRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  VehicleRepository create(Ref ref) {
    return vehicleRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(VehicleRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<VehicleRepository>(value),
    );
  }
}

String _$vehicleRepositoryHash() => r'3920f9d1fb300722311c333824c3470703bd2892';

@ProviderFor(getVehiclesUseCase)
final getVehiclesUseCaseProvider = GetVehiclesUseCaseProvider._();

final class GetVehiclesUseCaseProvider
    extends $FunctionalProvider<GetVehicles, GetVehicles, GetVehicles>
    with $Provider<GetVehicles> {
  GetVehiclesUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'getVehiclesUseCaseProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$getVehiclesUseCaseHash();

  @$internal
  @override
  $ProviderElement<GetVehicles> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  GetVehicles create(Ref ref) {
    return getVehiclesUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GetVehicles value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GetVehicles>(value),
    );
  }
}

String _$getVehiclesUseCaseHash() =>
    r'528e4b971e98bddfbbed6a7322c616f09e88d46a';

/// The registry, for pickers (e.g. route history).

@ProviderFor(vehicleList)
final vehicleListProvider = VehicleListProvider._();

/// The registry, for pickers (e.g. route history).

final class VehicleListProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Vehicle>>,
          List<Vehicle>,
          FutureOr<List<Vehicle>>
        >
    with $FutureModifier<List<Vehicle>>, $FutureProvider<List<Vehicle>> {
  /// The registry, for pickers (e.g. route history).
  VehicleListProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'vehicleListProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$vehicleListHash();

  @$internal
  @override
  $FutureProviderElement<List<Vehicle>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<Vehicle>> create(Ref ref) {
    return vehicleList(ref);
  }
}

String _$vehicleListHash() => r'5eb0ec40bb3a8c9d0a48b7899bbef711978f420c';
