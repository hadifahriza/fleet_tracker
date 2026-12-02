import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../entities/vehicle.dart';

abstract interface class VehicleRepository {
  Future<Either<Failure, List<Vehicle>>> getVehicles();
}
