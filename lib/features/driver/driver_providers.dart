import 'dart:ui';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../core/core_providers.dart';
import '../../core/location/geolocator_location_source.dart';
import '../../l10n/app_localizations.dart';
import '../../simulator/simulator_providers.dart';
import '../auth/auth_providers.dart';
import '../tracking/data/datasources/not_configured_data_source.dart';
import 'data/datasources/driver_local_data_source.dart';
import 'data/datasources/position_upload_remote_data_source.dart';
import 'data/repositories/driver_local_repositories.dart';
import 'data/repositories/driver_location_repository_impl.dart';
import 'data/repositories/position_upload_repository_impl.dart';
import 'domain/repositories/driver_repositories.dart';
import 'domain/usecases/driver_usecases.dart';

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
