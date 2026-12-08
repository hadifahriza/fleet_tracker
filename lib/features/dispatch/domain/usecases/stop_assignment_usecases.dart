import 'package:fpdart/fpdart.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/clock.dart';
import '../entities/stop_draft.dart';
import '../repositories/stop_assignment_repository.dart';

DateTime _dayOf(DateTime t) => DateTime(t.year, t.month, t.day);

/// A vehicle's round for a day. Any time of day selects that whole day.
class GetAssignedStops {
  const GetAssignedStops(this._repository);
  final StopAssignmentRepository _repository;

  Future<Either<Failure, List<StopDraft>>> call(
    String vehicleId,
    DateTime day,
  ) => _repository.stopsFor(vehicleId, _dayOf(day));
}

/// Saves a vehicle's round for a day.
///
/// Rules, checked before anything is sent:
/// - every stop has a name (trimmed), so the driver never sees an unnamed
///   pin;
/// - no more than [AppConstants.maxStopsPerRound] stops, a sanity limit
///   for one vehicle's day;
/// - not for a day that has already passed: a driver can no longer act on
///   it, and the history should show what was really planned.
///
/// An empty round is allowed: it clears the vehicle's stops for the day.
class SaveAssignedStops {
  const SaveAssignedStops(this._repository, {Clock clock = systemClock})
    : _clock = clock;

  final StopAssignmentRepository _repository;
  final Clock _clock;

  Future<Either<Failure, List<StopDraft>>> call(
    String vehicleId,
    DateTime day,
    List<StopDraft> stops,
  ) {
    final target = _dayOf(day);
    ValidationIssue? issue;
    if (target.isBefore(_dayOf(_clock()))) {
      issue = ValidationIssue.assignDayInPast;
    } else if (stops.length > AppConstants.maxStopsPerRound) {
      issue = ValidationIssue.tooManyStops;
    } else if (stops.any((s) => s.name.trim().isEmpty)) {
      issue = ValidationIssue.emptyStopName;
    }
    if (issue != null) return Future.value(Left(ValidationFailure(issue)));
    return _repository.save(vehicleId, target, [
      for (final s in stops)
        StopDraft(id: s.id, name: s.name.trim(), point: s.point),
    ]);
  }
}
