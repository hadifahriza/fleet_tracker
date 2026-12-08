import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/error/guard.dart';
import '../../../../core/utils/clock.dart';
import '../../../../core/utils/geo.dart';
import '../../domain/entities/destination.dart';
import '../../domain/entities/route_plan.dart';
import '../../domain/repositories/itinerary_repositories.dart';
import '../datasources/itinerary_local_data_source.dart';
import '../datasources/routing_remote_data_source.dart';
import '../datasources/stops_remote_data_source.dart';

class ItineraryRepositoryImpl implements ItineraryRepository {
  const ItineraryRepositoryImpl({
    required ItineraryLocalDataSource local,
    required StopsRemoteDataSource remote,
    Clock clock = systemClock,
  }) : _local = local,
       _remote = remote,
       _clock = clock;

  final ItineraryLocalDataSource _local;
  final StopsRemoteDataSource _remote;
  final Clock _clock;

  @override
  Future<Either<Failure, List<Destination>>> destinations() =>
      guard(_local.all);

  @override
  Future<Either<Failure, List<Destination>>> refreshAssigned(
    String vehicleId,
    DateTime day,
  ) => guard(() async {
    final stops = await _remote.fetchStops(vehicleId, day);
    await _local.replaceAssigned([for (final s in stops) s.toEntity()]);
    return _local.all();
  });

  @override
  Future<Either<Failure, Destination>> addOwn(String name, GeoPoint point) =>
      guard(() => _local.addOwn(name, point, _clock()));

  @override
  Future<Either<Failure, Unit>> remove(String id) => guard(() async {
    await _local.remove(id);
    return unit;
  });

  @override
  Future<Either<Failure, Unit>> markArrived(String id, DateTime at) =>
      guard(() async {
        await _local.markArrived(id, at);
        return unit;
      });

  @override
  Future<Either<Failure, Unit>> clear() => guard(() async {
    await _local.clear();
    return unit;
  });
}

class RoutingRepositoryImpl implements RoutingRepository {
  const RoutingRepositoryImpl(this._remote);
  final OsrmRoutingDataSource _remote;

  @override
  Future<Either<Failure, RoutePlan>> route(GeoPoint from, GeoPoint to) =>
      guard(() => _remote.route(from, to));
}
