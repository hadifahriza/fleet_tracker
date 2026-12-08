import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/error/guard.dart';
import '../../../tracking/data/models/vehicle_position_model.dart';
import '../../../tracking/domain/entities/vehicle_position.dart';
import '../../domain/repositories/driver_repositories.dart';
import '../datasources/position_upload_remote_data_source.dart';

class PositionUploadRepositoryImpl implements PositionUploadRepository {
  const PositionUploadRepositoryImpl(this._remote);
  final PositionUploadRemoteDataSource _remote;

  @override
  Future<Either<Failure, Unit>> upload(
    String vehicleId,
    List<VehiclePosition> positions,
  ) => guard(() async {
    await _remote.uploadPositions(vehicleId, [
      for (final p in positions) VehiclePositionModel.fromEntity(p),
    ]);
    return unit;
  });
}
