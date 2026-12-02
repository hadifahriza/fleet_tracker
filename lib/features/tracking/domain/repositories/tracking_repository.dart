import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../entities/vehicle_position.dart';

abstract interface class TrackingRepository {
  /// Emits batches of fresh positions. Batching (instead of one event per
  /// vehicle) lets the map redraw once per tick even with 500 vehicles.
  Stream<Either<Failure, List<VehiclePosition>>> watchPositions();
}
