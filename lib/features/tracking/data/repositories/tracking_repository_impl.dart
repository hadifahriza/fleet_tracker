import 'package:fpdart/fpdart.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/vehicle_position.dart';
import '../../domain/repositories/tracking_repository.dart';
import '../datasources/tracking_remote_data_source.dart';

class TrackingRepositoryImpl implements TrackingRepository {
  const TrackingRepositoryImpl(this._remote);
  final TrackingRemoteDataSource _remote;

  @override
  Stream<Either<Failure, List<VehiclePosition>>> watchPositions() async* {
    try {
      await for (final batch in _remote.watchPositions()) {
        yield Right([for (final m in batch) m.toEntity()]);
      }
    } on Failure catch (f) {
      yield Left(f);
    } on UnauthorizedException {
      yield const Left(SessionExpiredFailure());
    } on NetworkException {
      yield const Left(NetworkFailure());
    } catch (e) {
      yield Left(UnexpectedFailure(e));
    }
  }
}
