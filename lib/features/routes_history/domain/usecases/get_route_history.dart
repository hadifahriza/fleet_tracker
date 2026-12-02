import 'package:fpdart/fpdart.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/time_range.dart';
import '../entities/route_history.dart';
import '../repositories/route_history_repository.dart';
import 'detect_trips_and_stops.dart';

/// Loads a vehicle's track for replay and summarises it into trips/stops.
///
/// The range is validated here, before any I/O, because an unbounded query
/// is the easiest way to freeze the replay slider on a phone.
class GetRouteHistory {
  const GetRouteHistory(
    this._repository, {
    DetectTripsAndStops detectTrips = const DetectTripsAndStops(),
    Duration maxRange = AppConstants.maxHistoryRange,
  }) : _detectTrips = detectTrips,
       _maxRange = maxRange;

  final RouteHistoryRepository _repository;
  final DetectTripsAndStops _detectTrips;
  final Duration _maxRange;

  Future<Either<Failure, RouteHistory>> call(
    String vehicleId,
    TimeRange range,
  ) async {
    if (!range.end.isAfter(range.start)) {
      return const Left(ValidationFailure(ValidationIssue.invalidTimeRange));
    }
    if (range.duration > _maxRange) {
      return const Left(ValidationFailure(ValidationIssue.timeRangeTooLong));
    }
    final result = await _repository.getRoute(vehicleId, range);
    return result.map((points) {
      final sorted = [...points]
        ..sort((a, b) => a.recordedAt.compareTo(b.recordedAt));
      return RouteHistory(points: sorted, summary: _detectTrips(sorted));
    });
  }
}
