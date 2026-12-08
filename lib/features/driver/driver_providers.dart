import 'dart:ui';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../core/core_providers.dart';
import '../../core/location/geolocator_location_source.dart';
import '../../core/network/api_client.dart';
import '../../l10n/app_localizations.dart';
import '../../simulator/simulator_providers.dart';
import '../auth/auth_providers.dart';
import '../tracking/data/datasources/not_configured_data_source.dart';
import 'data/datasources/driver_local_data_source.dart';
import 'data/datasources/itinerary_local_data_source.dart';
import 'data/datasources/position_upload_remote_data_source.dart';
import 'data/datasources/routing_remote_data_source.dart';
import 'data/datasources/stops_remote_data_source.dart';
import 'data/repositories/driver_local_repositories.dart';
import 'data/repositories/driver_location_repository_impl.dart';
import 'data/repositories/itinerary_repositories_impl.dart';
import 'data/repositories/position_upload_repository_impl.dart';
import 'domain/repositories/driver_repositories.dart';
import 'domain/repositories/itinerary_repositories.dart';
import 'domain/usecases/driver_usecases.dart';
import 'domain/usecases/itinerary_usecases.dart';

part 'driver_providers.g.dart';

// Dependency wiring for driver mode. Uploads go where the rest of the app
// reads from: the simulator when it is on, otherwise the REST backend.

@Riverpod(keepAlive: true)
DriverLocalDataSource driverLocalDataSource(Ref ref) =>
    DriverLocalDataSource(ref.watch(appDatabaseProvider));

@Riverpod(keepAlive: true)
DriverShiftRepository driverShiftRepository(Ref ref) =>
    DriverShiftRepositoryImpl(ref.watch(driverLocalDataSourceProvider));

@Riverpod(keepAlive: true)
PositionQueueRepository positionQueueRepository(Ref ref) =>
    PositionQueueRepositoryImpl(ref.watch(driverLocalDataSourceProvider));

@Riverpod(keepAlive: true)
PositionUploadRemoteDataSource positionUploadRemoteDataSource(Ref ref) {
  final simulator = ref.watch(fleetSimulatorProvider);
  if (simulator != null) return simulator;
  final api = ref.watch(apiClientProvider);
  if (api != null) return PositionUploadRemoteDataSourceImpl(api);
  return const NotConfiguredDataSource();
}

@Riverpod(keepAlive: true)
PositionUploadRepository positionUploadRepository(Ref ref) =>
    PositionUploadRepositoryImpl(
      ref.watch(positionUploadRemoteDataSourceProvider),
    );

@Riverpod(keepAlive: true)
DriverLocationRepository driverLocationRepository(Ref ref) {
  // No BuildContext here, so the notification follows the device language
  // directly (English unless it is Indonesian).
  final language = PlatformDispatcher.instance.locale.languageCode;
  final l10n = lookupAppLocalizations(Locale(language == 'id' ? 'id' : 'en'));
  return DriverLocationRepositoryImpl(
    const GeolocatorLocationSource(),
    notificationTitle: l10n.driverNotificationTitle,
    notificationText: l10n.driverNotificationText,
  );
}

@Riverpod(keepAlive: true)
StartShift startShiftUseCase(Ref ref) => StartShift(
  ref.watch(driverShiftRepositoryProvider),
  clock: ref.watch(clockProvider),
);

@Riverpod(keepAlive: true)
EndShift endShiftUseCase(Ref ref) =>
    EndShift(ref.watch(driverShiftRepositoryProvider));

@Riverpod(keepAlive: true)
GetCurrentShift getCurrentShiftUseCase(Ref ref) =>
    GetCurrentShift(ref.watch(driverShiftRepositoryProvider));

@Riverpod(keepAlive: true)
CountQueuedPositions countQueuedPositionsUseCase(Ref ref) =>
    CountQueuedPositions(ref.watch(positionQueueRepositoryProvider));

@Riverpod(keepAlive: true)
RecordDriverFix recordDriverFixUseCase(Ref ref) =>
    RecordDriverFix(ref.watch(positionQueueRepositoryProvider));

@Riverpod(keepAlive: true)
FlushPositionQueue flushPositionQueueUseCase(Ref ref) => FlushPositionQueue(
  ref.watch(positionQueueRepositoryProvider),
  ref.watch(positionUploadRepositoryProvider),
);

/// Upload retry timing. Overridden in tests for deterministic jitter.
@Riverpod(keepAlive: true)
UploadBackoff uploadBackoff(Ref ref) => UploadBackoff();

// --- Destinations and routing ------------------------------------------------

@Riverpod(keepAlive: true)
StopsRemoteDataSource stopsRemoteDataSource(Ref ref) {
  final simulator = ref.watch(fleetSimulatorProvider);
  if (simulator != null) return simulator;
  final api = ref.watch(apiClientProvider);
  if (api != null) return StopsRemoteDataSourceImpl(api);
  return const NotConfiguredDataSource();
}

@Riverpod(keepAlive: true)
ItineraryRepository itineraryRepository(Ref ref) => ItineraryRepositoryImpl(
  local: ItineraryLocalDataSource(ref.watch(appDatabaseProvider)),
  remote: ref.watch(stopsRemoteDataSourceProvider),
  clock: ref.watch(clockProvider),
);

/// Road routing, or null when `ROUTING_URL` is empty (straight lines only).
/// No auth header: the routing server is not the fleet backend.
@Riverpod(keepAlive: true)
RoutingRepository? routingRepository(Ref ref) {
  final url = ref.watch(appConfigProvider).routingUrl;
  if (url.isEmpty) return null;
  final client = ApiClient.create(
    baseUrl: url,
    readToken: () async => null,
    timeout: const Duration(seconds: 10),
  );
  ref.onDispose(client.close);
  return RoutingRepositoryImpl(OsrmRoutingDataSource(client));
}

@Riverpod(keepAlive: true)
GetItinerary getItineraryUseCase(Ref ref) =>
    GetItinerary(ref.watch(itineraryRepositoryProvider));

@Riverpod(keepAlive: true)
RefreshItinerary refreshItineraryUseCase(Ref ref) =>
    RefreshItinerary(ref.watch(itineraryRepositoryProvider));

@Riverpod(keepAlive: true)
AddOwnStop addOwnStopUseCase(Ref ref) =>
    AddOwnStop(ref.watch(itineraryRepositoryProvider));

@Riverpod(keepAlive: true)
RemoveOwnStop removeOwnStopUseCase(Ref ref) =>
    RemoveOwnStop(ref.watch(itineraryRepositoryProvider));

@Riverpod(keepAlive: true)
MarkArrived markArrivedUseCase(Ref ref) => MarkArrived(
  ref.watch(itineraryRepositoryProvider),
  clock: ref.watch(clockProvider),
);

@Riverpod(keepAlive: true)
ClearItinerary clearItineraryUseCase(Ref ref) =>
    ClearItinerary(ref.watch(itineraryRepositoryProvider));

@Riverpod(keepAlive: true)
PlanRoute planRouteUseCase(Ref ref) =>
    PlanRoute(ref.watch(routingRepositoryProvider));
