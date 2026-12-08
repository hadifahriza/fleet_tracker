import 'dart:async';
import 'dart:math' as math;

import 'package:fleet_tracker/core/error/failures.dart';
import 'package:fleet_tracker/features/driver/domain/entities/device_fix.dart';
import 'package:fleet_tracker/features/driver/domain/entities/driver_shift.dart';
import 'package:fleet_tracker/features/driver/domain/entities/queued_position.dart';
import 'package:fleet_tracker/features/driver/domain/repositories/driver_repositories.dart';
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
