import '../../../../core/network/api_client.dart';
import '../../../tracking/data/models/vehicle_position_model.dart';

/// Receives samples recorded in driver mode. Implemented by the REST client
/// and by the simulator, like the other remote data sources.
abstract interface class PositionUploadRemoteDataSource {
  Future<void> uploadPositions(
    String vehicleId,
    List<VehiclePositionModel> positions,
  );
}

/// `POST /vehicles/{id}/positions` with `{"positions":[VehiclePosition, …]}`,
/// the same shape as a WebSocket frame. The server must treat
/// (vehicle_id, recorded_at) as a key, so a batch sent twice is harmless.
class PositionUploadRemoteDataSourceImpl
    implements PositionUploadRemoteDataSource {
  const PositionUploadRemoteDataSourceImpl(this._api);
  final ApiClient _api;

  @override
  Future<void> uploadPositions(
    String vehicleId,
    List<VehiclePositionModel> positions,
  ) => _api.post(
    '/vehicles/${Uri.encodeComponent(vehicleId)}/positions',
    body: {
      // UTC with a "Z": a local DateTime would serialise without an offset,
      // and the server would read Jakarta time as its own.
      'positions': [
        for (final p in positions)
          p.copyWith(recordedAt: p.recordedAt.toUtc()).toJson(),
      ],
    },
  );
}
