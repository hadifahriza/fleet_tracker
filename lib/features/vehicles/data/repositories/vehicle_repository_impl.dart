import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/error/guard.dart';
import '../../domain/entities/vehicle.dart';
import '../../domain/repositories/vehicle_repository.dart';
import '../datasources/vehicle_remote_data_source.dart';

class VehicleRepositoryImpl implements VehicleRepository {
  const VehicleRepositoryImpl(this._remote);
  final VehicleRemoteDataSource _remote;

  @override
  Future<Either<Failure, List<Vehicle>>> getVehicles() => guard(() async {
    final models = await _remote.fetchVehicles();
    return [for (final m in models) m.toEntity()];
  });
}
