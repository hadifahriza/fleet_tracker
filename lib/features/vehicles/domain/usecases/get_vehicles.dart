import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../entities/vehicle.dart';
import '../repositories/vehicle_repository.dart';

/// Loads the fleet registry, sorted by name so every list in the UI shows the
/// same order regardless of what the backend returns.
class GetVehicles {
  const GetVehicles(this._repository);
  final VehicleRepository _repository;

  Future<Either<Failure, List<Vehicle>>> call() async {
    final result = await _repository.getVehicles();
    return result.map(
      (vehicles) => [...vehicles]..sort((a, b) => a.name.compareTo(b.name)),
    );
  }
}
