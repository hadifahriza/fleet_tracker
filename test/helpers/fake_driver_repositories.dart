import 'dart:async';
import 'dart:math' as math;

import 'package:fleet_tracker/core/error/failures.dart';
import 'package:fleet_tracker/core/utils/geo.dart';
import 'package:fleet_tracker/features/driver/domain/entities/destination.dart';
import 'package:fleet_tracker/features/driver/domain/entities/device_fix.dart';
import 'package:fleet_tracker/features/driver/domain/entities/driver_shift.dart';
import 'package:fleet_tracker/features/driver/domain/entities/queued_position.dart';
import 'package:fleet_tracker/features/driver/domain/entities/route_plan.dart';
import 'package:fleet_tracker/features/driver/domain/repositories/driver_repositories.dart';
import 'package:fleet_tracker/features/driver/domain/repositories/itinerary_repositories.dart';
import 'package:fleet_tracker/features/tracking/domain/entities/vehicle_position.dart';
import 'package:fpdart/fpdart.dart';

// In-memory stand-ins for driver mode's repositories.

/// In-memory queue with insertion-ordered ids.
class FakeQueue implements PositionQueueRepository {
  final items = <QueuedPosition>[];
  var _nextId = 1;

  List<VehiclePosition> get positions => [for (final q in items) q.position];

  @override
  Future<Either<Failure, Unit>> enqueue(VehiclePosition position) async {
    items.add(QueuedPosition(id: _nextId++, position: position));
    return const Right(unit);
  }

  @override
  Future<Either<Failure, List<QueuedPosition>>> oldest(int limit) async =>
      Right(items.take(limit).toList());

  @override
  Future<Either<Failure, Unit>> remove(List<int> ids) async {
    items.removeWhere((q) => ids.contains(q.id));
    return const Right(unit);
  }

  @override
  Future<Either<Failure, int>> count() async => Right(items.length);

  @override
  Future<Either<Failure, int>> trimTo(int max) async {
    final drop = math.max(0, items.length - max);
    items.removeRange(0, drop);
    return Right(drop);
  }
}

/// Records uploads; [respond] decides each answer.
class FakeUpload implements PositionUploadRepository {
  FakeUpload([this.respond]);

  Either<Failure, Unit> Function(String vehicleId, int call)? respond;
  final calls = <(String, List<VehiclePosition>)>[];

  @override
  Future<Either<Failure, Unit>> upload(
    String vehicleId,
    List<VehiclePosition> positions,
  ) async {
    calls.add((vehicleId, positions));
    return respond?.call(vehicleId, calls.length) ?? const Right(unit);
  }
}

class FakeShifts implements DriverShiftRepository {
  DriverShift? stored;

  @override
  Future<Either<Failure, DriverShift?>> currentShift() async => Right(stored);

  @override
  Future<Either<Failure, Unit>> saveShift(DriverShift shift) async {
    stored = shift;
    return const Right(unit);
  }

  @override
  Future<Either<Failure, Unit>> clearShift() async {
    stored = null;
    return const Right(unit);
  }
}

/// GPS the test drives by hand; [hasListener] tells whether GPS is "on".
class FakeDriverLocation implements DriverLocationRepository {
  final controller = StreamController<Either<Failure, DeviceFix>>.broadcast();
  bool background = true;

  bool get hasListener => controller.hasListener;

  @override
  Future<bool> hasBackgroundAccess() async => background;

  @override
  Future<bool> requestBackgroundAccess() async => background;

  @override
  Stream<Either<Failure, DeviceFix>> watchFixes() => controller.stream;
}

/// In-memory itinerary. [assigned] is what the "server" returns; set
/// [refreshFailure] to make refreshing fail.
class FakeItinerary implements ItineraryRepository {
  List<AssignedStop> assigned = const [];
  Failure? refreshFailure;
  final stored = <Destination>[];
  var refreshes = 0;
  var _ownId = 0;

  List<Destination> get _ordered => [
    for (final d in stored)
      if (!d.isOwn) d,
    for (final d in stored)
      if (d.isOwn) d,
  ];

  @override
  Future<Either<Failure, List<Destination>>> destinations() async =>
      Right(_ordered);

  @override
  Future<Either<Failure, List<Destination>>> refreshAssigned(
    String vehicleId,
    DateTime day,
  ) async {
    refreshes++;
    if (refreshFailure case final failure?) return Left(failure);
    final arrived = {for (final d in stored) d.id: d.arrivedAt};
    stored
      ..removeWhere((d) => !d.isOwn)
      ..insertAll(0, [
        for (final s in assigned)
          Destination(
            id: 'a:${s.id}',
            name: s.name,
            point: s.point,
            isOwn: false,
            arrivedAt: arrived['a:${s.id}'],
          ),
      ]);
    return Right(_ordered);
  }

  @override
  Future<Either<Failure, Destination>> addOwn(
    String name,
    GeoPoint point,
  ) async {
    final stop = Destination(
      id: 'o:${_ownId++}',
      name: name,
      point: point,
      isOwn: true,
    );
    stored.add(stop);
    return Right(stop);
  }

  @override
  Future<Either<Failure, Unit>> remove(String id) async {
    stored.removeWhere((d) => d.id == id);
    return const Right(unit);
  }

  @override
  Future<Either<Failure, Unit>> markArrived(String id, DateTime at) async {
    final i = stored.indexWhere((d) => d.id == id);
    final d = stored[i];
    stored[i] = Destination(
      id: d.id,
      name: d.name,
      point: d.point,
      isOwn: d.isOwn,
      arrivedAt: at,
    );
    return const Right(unit);
  }

  @override
  Future<Either<Failure, Unit>> clear() async {
    stored.clear();
    return const Right(unit);
  }
}

/// Routing that answers with a two-point "road" route, or [failure].
class FakeRouting implements RoutingRepository {
  Failure? failure;
  final calls = <(GeoPoint, GeoPoint)>[];

  @override
  Future<Either<Failure, RoutePlan>> route(GeoPoint from, GeoPoint to) async {
    calls.add((from, to));
    if (failure case final f?) return Left(f);
    return Right(
      RoutePlan(
        points: [from, to],
        distanceMeters: 2500,
        duration: const Duration(minutes: 7),
        followsRoads: true,
      ),
    );
  }
}
