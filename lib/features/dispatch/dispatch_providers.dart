import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../core/core_providers.dart';
import '../driver/driver_providers.dart';
import 'data/repositories/stop_assignment_repository_impl.dart';
import 'domain/repositories/stop_assignment_repository.dart';
import 'domain/usecases/stop_assignment_usecases.dart';

part 'dispatch_providers.g.dart';

// Dependency wiring for dispatch: the admin assigning stops to vehicles.
// It shares the stops data source with driver mode (simulator, REST or not
// configured), so both sides always talk to the same backend.

@Riverpod(keepAlive: true)
StopAssignmentRepository stopAssignmentRepository(Ref ref) =>
    StopAssignmentRepositoryImpl(ref.watch(stopsRemoteDataSourceProvider));

@Riverpod(keepAlive: true)
GetAssignedStops getAssignedStopsUseCase(Ref ref) =>
    GetAssignedStops(ref.watch(stopAssignmentRepositoryProvider));

@Riverpod(keepAlive: true)
SaveAssignedStops saveAssignedStopsUseCase(Ref ref) => SaveAssignedStops(
  ref.watch(stopAssignmentRepositoryProvider),
  clock: ref.watch(clockProvider),
);
