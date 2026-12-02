// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tracking_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Simulator when enabled, otherwise the WebSocket server, otherwise a
/// source that reports "not configured".

@ProviderFor(trackingRemoteDataSource)
final trackingRemoteDataSourceProvider = TrackingRemoteDataSourceProvider._();

/// Simulator when enabled, otherwise the WebSocket server, otherwise a
/// source that reports "not configured".

final class TrackingRemoteDataSourceProvider
    extends
        $FunctionalProvider<
          TrackingRemoteDataSource,
          TrackingRemoteDataSource,
          TrackingRemoteDataSource
        >
    with $Provider<TrackingRemoteDataSource> {
  /// Simulator when enabled, otherwise the WebSocket server, otherwise a
  /// source that reports "not configured".
  TrackingRemoteDataSourceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'trackingRemoteDataSourceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$trackingRemoteDataSourceHash();

  @$internal
  @override
  $ProviderElement<TrackingRemoteDataSource> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  TrackingRemoteDataSource create(Ref ref) {
    return trackingRemoteDataSource(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TrackingRemoteDataSource value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TrackingRemoteDataSource>(value),
    );
  }
}

String _$trackingRemoteDataSourceHash() =>
    r'e4ae5747ee0c0ff07b38fdd88363a47756395369';

@ProviderFor(trackingRepository)
final trackingRepositoryProvider = TrackingRepositoryProvider._();

final class TrackingRepositoryProvider
    extends
        $FunctionalProvider<
          TrackingRepository,
          TrackingRepository,
          TrackingRepository
        >
    with $Provider<TrackingRepository> {
  TrackingRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'trackingRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$trackingRepositoryHash();

  @$internal
  @override
  $ProviderElement<TrackingRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  TrackingRepository create(Ref ref) {
    return trackingRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TrackingRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TrackingRepository>(value),
    );
  }
}

String _$trackingRepositoryHash() =>
    r'c083b0caa904386f947a55e6ad74a975939b79fe';

@ProviderFor(watchLiveFleetUseCase)
final watchLiveFleetUseCaseProvider = WatchLiveFleetUseCaseProvider._();

final class WatchLiveFleetUseCaseProvider
    extends $FunctionalProvider<WatchLiveFleet, WatchLiveFleet, WatchLiveFleet>
    with $Provider<WatchLiveFleet> {
  WatchLiveFleetUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'watchLiveFleetUseCaseProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$watchLiveFleetUseCaseHash();

  @$internal
  @override
  $ProviderElement<WatchLiveFleet> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  WatchLiveFleet create(Ref ref) {
    return watchLiveFleetUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(WatchLiveFleet value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<WatchLiveFleet>(value),
    );
  }
}

String _$watchLiveFleetUseCaseHash() =>
    r'454d884517ce29da560ca12a23266d66b3508124';

@ProviderFor(deviceLocationRepository)
final deviceLocationRepositoryProvider = DeviceLocationRepositoryProvider._();

final class DeviceLocationRepositoryProvider
    extends
        $FunctionalProvider<
          DeviceLocationRepository,
          DeviceLocationRepository,
          DeviceLocationRepository
        >
    with $Provider<DeviceLocationRepository> {
  DeviceLocationRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'deviceLocationRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$deviceLocationRepositoryHash();

  @$internal
  @override
  $ProviderElement<DeviceLocationRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  DeviceLocationRepository create(Ref ref) {
    return deviceLocationRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DeviceLocationRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DeviceLocationRepository>(value),
    );
  }
}

String _$deviceLocationRepositoryHash() =>
    r'91e90e6c220bceca036b61a0caf0eb583bd65247';

@ProviderFor(checkLocationAccessUseCase)
final checkLocationAccessUseCaseProvider =
    CheckLocationAccessUseCaseProvider._();

final class CheckLocationAccessUseCaseProvider
    extends
        $FunctionalProvider<
          CheckLocationAccess,
          CheckLocationAccess,
          CheckLocationAccess
        >
    with $Provider<CheckLocationAccess> {
  CheckLocationAccessUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'checkLocationAccessUseCaseProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$checkLocationAccessUseCaseHash();

  @$internal
  @override
  $ProviderElement<CheckLocationAccess> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  CheckLocationAccess create(Ref ref) {
    return checkLocationAccessUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CheckLocationAccess value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CheckLocationAccess>(value),
    );
  }
}

String _$checkLocationAccessUseCaseHash() =>
    r'ac4d8ab8ddef83441d9c1ca701c7cdff2af03c2b';

@ProviderFor(requestLocationAccessUseCase)
final requestLocationAccessUseCaseProvider =
    RequestLocationAccessUseCaseProvider._();

final class RequestLocationAccessUseCaseProvider
    extends
        $FunctionalProvider<
          RequestLocationAccess,
          RequestLocationAccess,
          RequestLocationAccess
        >
    with $Provider<RequestLocationAccess> {
  RequestLocationAccessUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'requestLocationAccessUseCaseProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$requestLocationAccessUseCaseHash();

  @$internal
  @override
  $ProviderElement<RequestLocationAccess> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  RequestLocationAccess create(Ref ref) {
    return requestLocationAccessUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RequestLocationAccess value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RequestLocationAccess>(value),
    );
  }
}

String _$requestLocationAccessUseCaseHash() =>
    r'30f3617df9bc2a84e2b2fd595455e8fc76eb3dcb';

@ProviderFor(getDeviceLocationUseCase)
final getDeviceLocationUseCaseProvider = GetDeviceLocationUseCaseProvider._();

final class GetDeviceLocationUseCaseProvider
    extends
        $FunctionalProvider<
          GetDeviceLocation,
          GetDeviceLocation,
          GetDeviceLocation
        >
    with $Provider<GetDeviceLocation> {
  GetDeviceLocationUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'getDeviceLocationUseCaseProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$getDeviceLocationUseCaseHash();

  @$internal
  @override
  $ProviderElement<GetDeviceLocation> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  GetDeviceLocation create(Ref ref) {
    return getDeviceLocationUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GetDeviceLocation value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GetDeviceLocation>(value),
    );
  }
}

String _$getDeviceLocationUseCaseHash() =>
    r'bb29fc78701d86469e4f58fe51b8eb86855c1a16';

@ProviderFor(openLocationSettingsUseCase)
final openLocationSettingsUseCaseProvider =
    OpenLocationSettingsUseCaseProvider._();

final class OpenLocationSettingsUseCaseProvider
    extends
        $FunctionalProvider<
          OpenLocationSettings,
          OpenLocationSettings,
          OpenLocationSettings
        >
    with $Provider<OpenLocationSettings> {
  OpenLocationSettingsUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'openLocationSettingsUseCaseProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$openLocationSettingsUseCaseHash();

  @$internal
  @override
  $ProviderElement<OpenLocationSettings> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  OpenLocationSettings create(Ref ref) {
    return openLocationSettingsUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(OpenLocationSettings value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<OpenLocationSettings>(value),
    );
  }
}

String _$openLocationSettingsUseCaseHash() =>
    r'a4de93f18baae54b9ba6d9467b7d2c43f1ca016d';
