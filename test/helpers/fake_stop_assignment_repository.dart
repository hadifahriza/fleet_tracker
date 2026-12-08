import 'dart:async';

import 'package:fleet_tracker/core/error/failures.dart';
import 'package:fleet_tracker/features/dispatch/domain/entities/stop_draft.dart';
import 'package:fleet_tracker/features/dispatch/domain/repositories/stop_assignment_repository.dart';
import 'package:fpdart/fpdart.dart';

/// In-memory rounds. Set [loadFailure] or [saveFailure] to fail the next
/// calls; new stops get ids `n1`, `n2` ... when saved.
class FakeStopAssignmentRepository implements StopAssignmentRepository {
  FakeStopAssignmentRepository({this.round = const []});

  List<StopDraft> round;
  Failure? loadFailure;
  Failure? saveFailure;

  DateTime? requestedDay;
  DateTime? savedDay;
  List<StopDraft>? saved;

  /// When set, saves wait for it, so a test can look at the saving state.
  Completer<void>? saveGate;
  var _nextId = 0;

  @override
  Future<Either<Failure, List<StopDraft>>> stopsFor(
    String vehicleId,
    DateTime day,
  ) async {
    requestedDay = day;
    if (loadFailure case final f?) return Left(f);
    return Right(round);
  }

  @override
  Future<Either<Failure, List<StopDraft>>> save(
    String vehicleId,
    DateTime day,
    List<StopDraft> stops,
  ) async {
    await saveGate?.future;
    if (saveFailure case final f?) return Left(f);
    savedDay = day;
    saved = stops;
    round = [
      for (final s in stops)
        StopDraft(id: s.id ?? 'n${++_nextId}', name: s.name, point: s.point),
    ];
    return Right(round);
  }
}
