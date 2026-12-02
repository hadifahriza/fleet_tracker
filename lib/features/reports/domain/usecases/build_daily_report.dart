import 'package:fpdart/fpdart.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/clock.dart';
import '../../../../core/utils/time_range.dart';
import '../../../routes_history/domain/repositories/route_history_repository.dart';
import '../../../routes_history/domain/usecases/detect_trips_and_stops.dart';
import '../../../tracking/domain/entities/vehicle_position.dart';
import '../../../vehicles/domain/entities/vehicle.dart';
import '../../../vehicles/domain/repositories/vehicle_repository.dart';
import '../entities/daily_report.dart';

/// Builds the fleet report for one calendar day (F7).
///
/// Every vehicle's track for the day goes through the same trip and stop
/// detection as the replay screen (F6), so the numbers on both screens
/// always agree.
///
/// - **Today** is reported up to now, not up to midnight.
/// - Routes are fetched [concurrency] vehicles at a time: fast enough for a
///   large fleet without sending hundreds of requests at once.
/// - The report fails as a whole if any vehicle's route fails. A row of
///   zeros for a vehicle that could not be loaded would look like a vehicle
///   that did not drive, which is worse than an explicit "Try again".
///   Offline, the route repository already falls back to its cache.
class BuildDailyReport {
  const BuildDailyReport(
    this._vehicles,
    this._routes, {
    DetectTripsAndStops detectTrips = const DetectTripsAndStops(),
    Clock clock = systemClock,
    int concurrency = AppConstants.reportFetchConcurrency,
  }) : _detectTrips = detectTrips,
       _clock = clock,
       _concurrency = concurrency;

  final VehicleRepository _vehicles;
  final RouteHistoryRepository _routes;
  final DetectTripsAndStops _detectTrips;
  final Clock _clock;
  final int _concurrency;

  Future<Either<Failure, DailyReport>> call(DateTime day) async {
    final now = _clock();
    final fullDay = TimeRange.day(day);
    if (!fullDay.start.isBefore(now)) {
      return const Left(ValidationFailure(ValidationIssue.reportDayInFuture));
    }
    final range = fullDay.end.isAfter(now)
        ? TimeRange(fullDay.start, now)
        : fullDay;

    final vehiclesResult = await _vehicles.getVehicles();
    final List<Vehicle> vehicles;
    switch (vehiclesResult) {
      case Left(:final value):
        return Left(value);
      case Right(:final value):
        vehicles = [...value]..sort(_byName);
    }

    final rows = <VehicleDayReport>[];
    for (var i = 0; i < vehicles.length; i += _concurrency) {
      final batch = vehicles.skip(i).take(_concurrency).toList();
      final results = await Future.wait([
        for (final vehicle in batch) _routes.getRoute(vehicle.id, range),
      ]);
      for (var j = 0; j < batch.length; j++) {
        switch (results[j]) {
          case Left(:final value):
            return Left(value);
          case Right(:final value):
            rows.add(_report(batch[j], value));
        }
      }
    }
    return Right(DailyReport(day: fullDay.start, vehicles: rows));
  }

  VehicleDayReport _report(Vehicle vehicle, List<VehiclePosition> points) {
    final sorted = [...points]
      ..sort((a, b) => a.recordedAt.compareTo(b.recordedAt));
    return VehicleDayReport(
      vehicle: vehicle,
      summary: _detectTrips(sorted),
      sampleCount: sorted.length,
    );
  }

  static int _byName(Vehicle a, Vehicle b) {
    final byName = a.name.toLowerCase().compareTo(b.name.toLowerCase());
    return byName != 0 ? byName : a.id.compareTo(b.id);
  }
}
