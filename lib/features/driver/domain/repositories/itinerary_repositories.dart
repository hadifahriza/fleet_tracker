import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/utils/geo.dart';
import '../entities/destination.dart';
import '../entities/route_plan.dart';

/// The shift's destinations, kept on the phone so the list works offline.
///
/// Assigned stops come from the fleet and are refreshed from the server;
/// the driver's own stops exist only here. Assigned stops come first, in
/// the order the server sends them, then the driver's own in the order they
/// were added.
abstract interface class ItineraryRepository {
  /// What is stored on the phone, without asking the server.
  Future<Either<Failure, List<Destination>>> destinations();

  /// Replaces the assigned stops with the server's list for [vehicleId] on
  /// [day], keeping arrivals for stops that are still on it. Own stops are
  /// untouched. Returns the updated list.
  Future<Either<Failure, List<Destination>>> refreshAssigned(
    String vehicleId,
    DateTime day,
  );

  Future<Either<Failure, Destination>> addOwn(String name, GeoPoint point);
  Future<Either<Failure, Unit>> remove(String id);
  Future<Either<Failure, Unit>> markArrived(String id, DateTime at);

  /// Forgets everything, at the end of a shift.
  Future<Either<Failure, Unit>> clear();
}

/// Road routing between two points.
abstract interface class RoutingRepository {
  Future<Either<Failure, RoutePlan>> route(GeoPoint from, GeoPoint to);
}
