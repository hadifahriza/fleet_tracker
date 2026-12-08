import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../core/core_providers.dart';
import '../../core/sharing/file_sharer.dart';
import '../../simulator/simulator_providers.dart';
import '../auth/auth_providers.dart';
import '../tracking/data/datasources/not_configured_data_source.dart';
import 'data/datasources/route_history_local_data_source.dart';
import 'data/datasources/route_history_remote_data_source.dart';
import 'data/datasources/share_link_remote_data_source.dart';
import 'data/repositories/route_history_repository_impl.dart';
import 'data/repositories/track_sharing_repositories_impl.dart';
import 'domain/repositories/route_history_repository.dart';
import 'domain/repositories/track_sharing_repositories.dart';
import 'domain/usecases/apply_retention_policy.dart';
import 'domain/usecases/get_route_history.dart';
import 'domain/usecases/interpolate_replay_frame.dart';
import 'domain/usecases/share_track.dart';

part 'routes_history_providers.g.dart';

// Dependency wiring for route history and replay.

@Riverpod(keepAlive: true)
RouteHistoryRemoteDataSource routeHistoryRemoteDataSource(Ref ref) {
  final simulator = ref.watch(fleetSimulatorProvider);
  if (simulator != null) return simulator;
  final api = ref.watch(apiClientProvider);
  if (api != null) return RouteHistoryRemoteDataSourceImpl(api);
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

// --- Export and share links --------------------------------------------------

@Riverpod(keepAlive: true)
FileSharer fileSharer(Ref ref) => FileSharer();

@Riverpod(keepAlive: true)
ExportTrack exportTrackUseCase(Ref ref) =>
    ExportTrack(TrackExportRepositoryImpl(ref.watch(fileSharerProvider)));

/// Share links need the fleet server, which hosts the page a link opens.
/// Null with the simulator on (the server would show different data from
/// the simulated history on screen) or without an API.
@Riverpod(keepAlive: true)
ShareLinkRepository? shareLinkRepository(Ref ref) {
  if (ref.watch(fleetSimulatorProvider) != null) return null;
  final api = ref.watch(apiClientProvider);
  if (api == null) return null;
  return ShareLinkRepositoryImpl(
    ShareLinkRemoteDataSource(api),
    ref.watch(fileSharerProvider),
  );
}

/// Null when share links are unavailable (see [shareLinkRepository]).
@Riverpod(keepAlive: true)
CreateShareLink? createShareLinkUseCase(Ref ref) {
  final repository = ref.watch(shareLinkRepositoryProvider);
  return repository == null ? null : CreateShareLink(repository);
}

@Riverpod(keepAlive: true)
ShareLinkMessage? shareLinkMessageUseCase(Ref ref) {
  final repository = ref.watch(shareLinkRepositoryProvider);
  return repository == null ? null : ShareLinkMessage(repository);
}
