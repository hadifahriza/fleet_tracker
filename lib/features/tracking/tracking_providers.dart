import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../core/core_providers.dart';
import '../../core/location/geolocator_location_source.dart';
import '../../simulator/simulator_providers.dart';
import '../auth/auth_providers.dart';
import '../vehicles/vehicles_providers.dart';
import 'data/datasources/not_configured_data_source.dart';
import 'data/datasources/tracking_remote_data_source.dart';
import 'data/repositories/device_location_repository_impl.dart';
import 'data/repositories/tracking_repository_impl.dart';
import 'domain/repositories/device_location_repository.dart';
import 'domain/repositories/tracking_repository.dart';
import 'domain/usecases/device_location.dart';
import 'domain/usecases/watch_live_fleet.dart';

part 'tracking_providers.g.dart';

// Dependency wiring for live tracking and device location.

/// Simulator when enabled, otherwise the WebSocket server, otherwise a
/// source that reports "not configured".
@Riverpod(keepAlive: true)
TrackingRemoteDataSource trackingRemoteDataSource(Ref ref) {
  final simulator = ref.watch(fleetSimulatorProvider);
  if (simulator != null) return simulator;
  final config = ref.watch(appConfigProvider);
  if (config.hasRealtimeServer) {
    return WebSocketTrackingDataSource(
      url: config.wsUrl,
      readToken: ref.watch(authLocalDataSourceProvider).readToken,
    );
  }
  return const NotConfiguredDataSource();
}

@Riverpod(keepAlive: true)
TrackingRepository trackingRepository(Ref ref) =>
    TrackingRepositoryImpl(ref.watch(trackingRemoteDataSourceProvider));

@Riverpod(keepAlive: true)
WatchLiveFleet watchLiveFleetUseCase(Ref ref) => WatchLiveFleet(
  getVehicles: ref.watch(getVehiclesUseCaseProvider),
  tracking: ref.watch(trackingRepositoryProvider),
  clock: ref.watch(clockProvider),
);

@Riverpod(keepAlive: true)
DeviceLocationRepository deviceLocationRepository(Ref ref) =>
    const DeviceLocationRepositoryImpl(GeolocatorLocationSource());

@Riverpod(keepAlive: true)
CheckLocationAccess checkLocationAccessUseCase(Ref ref) =>
    CheckLocationAccess(ref.watch(deviceLocationRepositoryProvider));

@Riverpod(keepAlive: true)
RequestLocationAccess requestLocationAccessUseCase(Ref ref) =>
    RequestLocationAccess(ref.watch(deviceLocationRepositoryProvider));

@Riverpod(keepAlive: true)
GetDeviceLocation getDeviceLocationUseCase(Ref ref) =>
    GetDeviceLocation(ref.watch(deviceLocationRepositoryProvider));

@Riverpod(keepAlive: true)
OpenLocationSettings openLocationSettingsUseCase(Ref ref) =>
    OpenLocationSettings(ref.watch(deviceLocationRepositoryProvider));
