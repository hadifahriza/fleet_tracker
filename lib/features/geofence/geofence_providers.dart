import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../core/core_providers.dart';
import '../../core/utils/ids.dart';
import 'data/datasources/geofence_local_data_source.dart';
import 'data/repositories/geofence_repository_impl.dart';
import 'domain/repositories/geofence_repository.dart';
import 'domain/usecases/detect_geofence_transitions.dart';
import 'domain/usecases/geofence_usecases.dart';

part 'geofence_providers.g.dart';

// Dependency wiring for geofencing (F5).

/// New zone ids. Overridden in tests for predictable ids.
@Riverpod(keepAlive: true)
IdGenerator geofenceIdGenerator(Ref ref) => randomId;

@Riverpod(keepAlive: true)
GeofenceRepository geofenceRepository(Ref ref) => GeofenceRepositoryImpl(
  GeofenceLocalDataSource(ref.watch(appDatabaseProvider)),
);

@Riverpod(keepAlive: true)
WatchGeofences watchGeofencesUseCase(Ref ref) =>
    WatchGeofences(ref.watch(geofenceRepositoryProvider));

@Riverpod(keepAlive: true)
SaveGeofence saveGeofenceUseCase(Ref ref) =>
    SaveGeofence(ref.watch(geofenceRepositoryProvider));

@Riverpod(keepAlive: true)
DeleteGeofence deleteGeofenceUseCase(Ref ref) =>
    DeleteGeofence(ref.watch(geofenceRepositoryProvider));

@Riverpod(keepAlive: true)
RecordGeofenceEvents recordGeofenceEventsUseCase(Ref ref) =>
    RecordGeofenceEvents(ref.watch(geofenceRepositoryProvider));

@Riverpod(keepAlive: true)
GetGeofenceEvents getGeofenceEventsUseCase(Ref ref) =>
    GetGeofenceEvents(ref.watch(geofenceRepositoryProvider));

@Riverpod(keepAlive: true)
DetectGeofenceTransitions detectGeofenceTransitionsUseCase(Ref ref) =>
    const DetectGeofenceTransitions();
