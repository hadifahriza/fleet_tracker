import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../entities/stop_draft.dart';

/// The stops the fleet assigns to a vehicle for a day: the list a driver on
/// that vehicle receives as their destinations.
abstract interface class StopAssignmentRepository {
  /// The current round, in visiting order. Every item has an id.
  Future<Either<Failure, List<StopDraft>>> stopsFor(
    String vehicleId,
    DateTime day,
  );

  /// Replaces the round with [stops], in this order. Returns the saved list,
  /// with ids for the new stops.
  Future<Either<Failure, List<StopDraft>>> save(
    String vehicleId,
    DateTime day,
    List<StopDraft> stops,
  );
}
