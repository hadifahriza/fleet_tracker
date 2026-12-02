import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/utils/clock.dart';
import '../repositories/route_history_repository.dart';

/// Deletes cached location history older than the configured retention
/// window (privacy requirement: location data must not live forever on the
/// device). Runs once at startup.
class ApplyRetentionPolicy {
  const ApplyRetentionPolicy(
    this._repository, {
    required this.retentionDays,
    Clock clock = systemClock,
  }) : _clock = clock;

  final RouteHistoryRepository _repository;
  final int retentionDays;
  final Clock _clock;

  /// Returns the number of deleted samples. A non-positive retention means
  /// "keep forever" and is a no-op.
  Future<Either<Failure, int>> call() async {
    if (retentionDays <= 0) return const Right(0);
    final cutoff = _clock().subtract(Duration(days: retentionDays));
    return _repository.deleteCachedBefore(cutoff);
  }
}
