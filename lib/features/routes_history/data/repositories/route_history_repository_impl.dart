import 'package:fpdart/fpdart.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/error/guard.dart';
import '../../../../core/utils/time_range.dart';
import '../../../tracking/domain/entities/vehicle_position.dart';
import '../../domain/repositories/route_history_repository.dart';
import '../datasources/route_history_local_data_source.dart';
import '../datasources/route_history_remote_data_source.dart';

/// Network-first with cache fallback: fresh data when online, the last cached
/// copy when not. A failed cache write never fails the request.
class RouteHistoryRepositoryImpl implements RouteHistoryRepository {
  const RouteHistoryRepositoryImpl({
    required RouteHistoryRemoteDataSource remote,
    required RouteHistoryLocalDataSource local,
  }) : _remote = remote,
       _local = local;

  final RouteHistoryRemoteDataSource _remote;
  final RouteHistoryLocalDataSource _local;

  @override
  Future<Either<Failure, List<VehiclePosition>>> getRoute(
    String vehicleId,
    TimeRange range,
  ) => guard(() async {
    try {
      final models = await _remote.fetchRoute(
        vehicleId,
        range.start,
        range.end,
      );
      try {
        await _local.saveAll(models);
      } on CacheException {
        // Caching is best effort.
      }
      return [for (final m in models) m.toEntity()];
    } on NetworkException {
      final cached = await _local.getRoute(vehicleId, range.start, range.end);
      if (cached.isEmpty) rethrow;
      return [for (final m in cached) m.toEntity()];
    }
  });

  @override
  Future<Either<Failure, int>> deleteCachedBefore(DateTime cutoff) =>
      guard(() => _local.deleteBefore(cutoff));
}
