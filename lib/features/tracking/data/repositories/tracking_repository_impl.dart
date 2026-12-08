import 'package:fpdart/fpdart.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/backoff.dart';
import '../../domain/entities/vehicle_position.dart';
import '../../domain/repositories/tracking_repository.dart';
import '../datasources/tracking_remote_data_source.dart';

/// Live positions that survive a dropped connection.
///
/// When the connection is lost the stream emits one [NetworkFailure] (so the
/// map can say "reconnecting" while still showing the last positions), waits
/// with exponential backoff and connects again. The backoff resets once a
/// connection delivers data, so a server that accepts and then immediately
/// drops the socket does not get hammered at the shortest delay.
///
/// A rejected token or any other failure ends the stream: retrying would not
/// help, and the UI has a specific fix for each.
class TrackingRepositoryImpl implements TrackingRepository {
  TrackingRepositoryImpl(
    this._remote, {
    ExponentialBackoff? backoff,
    Future<void> Function(Duration delay)? sleep,
  }) : _backoff =
           backoff ??
           ExponentialBackoff(
             base: AppConstants.realtimeReconnectBase,
             max: AppConstants.realtimeReconnectMax,
           ),
       _sleep = sleep ?? Future<void>.delayed;

  final TrackingRemoteDataSource _remote;
  final ExponentialBackoff _backoff;
  final Future<void> Function(Duration delay) _sleep;

  @override
  Stream<Either<Failure, List<VehiclePosition>>> watchPositions() async* {
    var failures = 0;
    while (true) {
      try {
        await for (final batch in _remote.watchPositions()) {
          failures = 0;
          yield Right([for (final m in batch) m.toEntity()]);
        }
        return;
      } on Failure catch (f) {
        yield Left(f);
        return;
      } on UnauthorizedException {
        yield const Left(SessionExpiredFailure());
        return;
      } on NetworkException {
        failures++;
      } catch (e) {
        yield Left(UnexpectedFailure(e));
        return;
      }
      yield const Left(NetworkFailure());
      await _sleep(_backoff.delayFor(failures));
    }
  }
}
