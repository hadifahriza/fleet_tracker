import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/error/guard.dart';
import '../../../tracking/domain/entities/vehicle_position.dart';
import '../../domain/entities/driver_shift.dart';
import '../../domain/entities/queued_position.dart';
import '../../domain/repositories/driver_repositories.dart';
import '../datasources/driver_local_data_source.dart';

class DriverShiftRepositoryImpl implements DriverShiftRepository {
  const DriverShiftRepositoryImpl(this._local);
  final DriverLocalDataSource _local;

  @override
  Future<Either<Failure, DriverShift?>> currentShift() =>
      guard(_local.readShift);

  @override
  Future<Either<Failure, Unit>> saveShift(DriverShift shift) => guard(() async {
    await _local.writeShift(shift);
    return unit;
  });

  @override
  Future<Either<Failure, Unit>> clearShift() => guard(() async {
    await _local.clearShift();
    return unit;
  });
}

class PositionQueueRepositoryImpl implements PositionQueueRepository {
  const PositionQueueRepositoryImpl(this._local);
  final DriverLocalDataSource _local;

  @override
  Future<Either<Failure, Unit>> enqueue(VehiclePosition position) =>
      guard(() async {
        await _local.enqueue(position);
        return unit;
      });

  @override
  Future<Either<Failure, List<QueuedPosition>>> oldest(int limit) =>
      guard(() => _local.oldest(limit));

  @override
  Future<Either<Failure, Unit>> remove(List<int> ids) => guard(() async {
    await _local.remove(ids);
    return unit;
  });

  @override
  Future<Either<Failure, int>> count() => guard(_local.count);

  @override
  Future<Either<Failure, int>> trimTo(int max) =>
      guard(() => _local.trimTo(max));
}
