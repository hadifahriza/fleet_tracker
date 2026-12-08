import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/error/guard.dart';
import '../../../../core/utils/geo.dart';
import '../../../driver/data/datasources/stops_remote_data_source.dart';
import '../../../driver/data/models/stop_model.dart';
import '../../domain/entities/stop_draft.dart';
import '../../domain/repositories/stop_assignment_repository.dart';

/// Reads and writes rounds through the same stops endpoint the driver app
/// reads, so what the admin saves is exactly what the driver receives.
class StopAssignmentRepositoryImpl implements StopAssignmentRepository {
  const StopAssignmentRepositoryImpl(this._remote);
  final StopsRemoteDataSource _remote;

  @override
  Future<Either<Failure, List<StopDraft>>> stopsFor(
    String vehicleId,
    DateTime day,
  ) => guard(() async => _toDrafts(await _remote.fetchStops(vehicleId, day)));

  @override
  Future<Either<Failure, List<StopDraft>>> save(
    String vehicleId,
    DateTime day,
    List<StopDraft> stops,
  ) => guard(() async {
    final saved = await _remote.saveStops(vehicleId, day, [
      for (final s in stops)
        StopDraftModel(
          id: s.id,
          name: s.name,
          lat: s.point.latitude,
          lng: s.point.longitude,
        ),
    ]);
    return _toDrafts(saved);
  });

  static List<StopDraft> _toDrafts(List<StopModel> stops) => [
    for (final s in stops)
      StopDraft(id: s.id, name: s.name, point: GeoPoint(s.lat, s.lng)),
  ];
}
