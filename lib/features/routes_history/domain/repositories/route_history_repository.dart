import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/utils/time_range.dart';
import '../../../tracking/domain/entities/vehicle_position.dart';

abstract interface class RouteHistoryRepository {
  /// Positions inside [range]. Implementations fall back to the local cache
  /// when the network is unavailable.
  Future<Either<Failure, List<VehiclePosition>>> getRoute(
    String vehicleId,
    TimeRange range,
  );

  /// Deletes cached positions recorded before [cutoff]. Returns rows removed.
  Future<Either<Failure, int>> deleteCachedBefore(DateTime cutoff);
}
