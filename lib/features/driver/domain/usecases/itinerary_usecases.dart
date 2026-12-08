import 'package:fpdart/fpdart.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/clock.dart';
import '../../../../core/utils/geo.dart';
import '../entities/destination.dart';
import '../entities/route_plan.dart';
import '../repositories/itinerary_repositories.dart';

/// The shift's destinations as stored on the phone.
class GetItinerary {
  const GetItinerary(this._repository);
  final ItineraryRepository _repository;

  Future<Either<Failure, List<Destination>>> call() =>
      _repository.destinations();
}

/// Fetches the vehicle's assigned stops for the shift's day.
class RefreshItinerary {
  const RefreshItinerary(this._repository);
  final ItineraryRepository _repository;

  Future<Either<Failure, List<Destination>>> call(
    String vehicleId,
    DateTime shiftStart,
  ) => _repository.refreshAssigned(
    vehicleId,
    DateTime(shiftStart.year, shiftStart.month, shiftStart.day),
  );
}

/// Adds a stop of the driver's own. The name is required, so the list
/// never shows an unnamed pin.
class AddOwnStop {
  const AddOwnStop(this._repository);
  final ItineraryRepository _repository;

  Future<Either<Failure, Destination>> call(String name, GeoPoint point) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      return Future.value(
        const Left(ValidationFailure(ValidationIssue.emptyStopName)),
      );
    }
    return _repository.addOwn(trimmed, point);
  }
}

/// Removes one of the driver's own stops. Assigned stops cannot be removed
/// on the phone; the driver marks them arrived (or skips them) instead.
class RemoveOwnStop {
  const RemoveOwnStop(this._repository);
  final ItineraryRepository _repository;

  Future<Either<Failure, Unit>> call(Destination stop) {
    if (!stop.isOwn) {
      return Future.value(const Left(UnexpectedFailure('Not an own stop')));
    }
    return _repository.remove(stop.id);
  }
}

class MarkArrived {
  const MarkArrived(this._repository, {Clock clock = systemClock})
    : _clock = clock;
  final ItineraryRepository _repository;
  final Clock _clock;

  Future<Either<Failure, Unit>> call(Destination stop) =>
      _repository.markArrived(stop.id, _clock());
}

class ClearItinerary {
  const ClearItinerary(this._repository);
  final ItineraryRepository _repository;

  Future<Either<Failure, Unit>> call() => _repository.clear();
}

/// Rules for moving through the list.
abstract final class ItineraryRules {
  /// The next place to drive to: the first one not reached yet.
  static Destination? next(List<Destination> stops) =>
      stops.where((s) => !s.isDone).firstOrNull;

  /// The unvisited destination the driver is at, if any: the closest one
  /// within [radiusMeters]. Any open stop counts, not only the next, so a
  /// driver who takes stops out of order still gets them ticked off.
  static Destination? arrivedAt(
    List<Destination> stops,
    GeoPoint position, {
    double radiusMeters = AppConstants.driverArrivalRadiusMeters,
  }) {
    Destination? best;
    var bestMeters = radiusMeters;
    for (final s in stops) {
      if (s.isDone) continue;
      final m = haversineKm(position, s.point) * 1000;
      if (m <= bestMeters) {
        best = s;
        bestMeters = m;
      }
    }
    return best;
  }

  /// Whether a route planned from [plannedFrom] to [plannedTo] at
  /// [plannedAt] should be planned again. Yes when the destination changed,
  /// or the driver is far from where it started and it is not too soon.
  static bool shouldReroute({
    required RoutePlan? plan,
    required String? plannedTo,
    required DateTime? plannedAt,
    required Destination next,
    required GeoPoint position,
    required DateTime now,
  }) {
    if (plan == null || plannedTo != next.id || plannedAt == null) {
      return true;
    }
    if (now.difference(plannedAt) < AppConstants.driverRerouteMinInterval) {
      return false;
    }
    final movedMeters = haversineKm(plan.start, position) * 1000;
    return movedMeters >= AppConstants.driverRerouteDistanceMeters ||
        // Retry the road route when the last one fell back to a line.
        !plan.followsRoads;
  }
}

/// Plans the way to the next destination. Uses road routing when it is
/// configured and reachable; otherwise a straight line with a time
/// estimated at [AppConstants.straightLineSpeedKmh], so the driver always
/// sees a direction and a distance.
class PlanRoute {
  const PlanRoute(this._routing);

  /// Null when no routing server is configured.
  final RoutingRepository? _routing;

  Future<RoutePlan> call(GeoPoint from, GeoPoint to) async {
    final routing = _routing;
    if (routing != null) {
      final result = await routing.route(from, to);
      if (result case Right(:final value)) return value;
    }
    return straightLine(from, to);
  }

  static RoutePlan straightLine(GeoPoint from, GeoPoint to) {
    final km = haversineKm(from, to);
    return RoutePlan(
      points: [from, to],
      distanceMeters: km * 1000,
      duration: Duration(
        seconds: (km / AppConstants.straightLineSpeedKmh * 3600).round(),
      ),
      followsRoads: false,
    );
  }
}
