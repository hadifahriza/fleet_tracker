import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../core/core_providers.dart';
import '../../simulator/simulator_providers.dart';
import '../auth/auth_providers.dart';
import '../tracking/data/datasources/not_configured_data_source.dart';
import 'data/datasources/route_history_local_data_source.dart';
import 'data/datasources/route_history_remote_data_source.dart';
import 'data/repositories/route_history_repository_impl.dart';
import 'domain/repositories/route_history_repository.dart';
import 'domain/usecases/apply_retention_policy.dart';
import 'domain/usecases/get_route_history.dart';
import 'domain/usecases/interpolate_replay_frame.dart';

part 'routes_history_providers.g.dart';

// Dependency wiring for route history and replay.

@Riverpod(keepAlive: true)
RouteHistoryRemoteDataSource routeHistoryRemoteDataSource(Ref ref) {
  final simulator = ref.watch(fleetSimulatorProvider);
  if (simulator != null) return simulator;
  final api = ref.watch(apiClientProvider);
  if (api != null) return HttpRouteHistoryRemoteDataSource(api);
  return const NotConfiguredDataSource();
}

@Riverpod(keepAlive: true)
RouteHistoryRepository routeHistoryRepository(Ref ref) =>
    RouteHistoryRepositoryImpl(
      remote: ref.watch(routeHistoryRemoteDataSourceProvider),
      local: RouteHistoryLocalDataSource(ref.watch(appDatabaseProvider)),
    );

@Riverpod(keepAlive: true)
GetRouteHistory getRouteHistoryUseCase(Ref ref) =>
    GetRouteHistory(ref.watch(routeHistoryRepositoryProvider));

@Riverpod(keepAlive: true)
InterpolateReplayFrame interpolateReplayFrameUseCase(Ref ref) =>
    const InterpolateReplayFrame();

@Riverpod(keepAlive: true)
ApplyRetentionPolicy applyRetentionPolicyUseCase(Ref ref) =>
    ApplyRetentionPolicy(
      ref.watch(routeHistoryRepositoryProvider),
      retentionDays: ref.watch(appConfigProvider).locationRetentionDays,
      clock: ref.watch(clockProvider),
    );
