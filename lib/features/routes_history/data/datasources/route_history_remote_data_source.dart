import '../../../../core/network/http_json_client.dart';
import '../../../tracking/data/models/vehicle_position_model.dart';

abstract interface class RouteHistoryRemoteDataSource {
  Future<List<VehiclePositionModel>> fetchRoute(
    String vehicleId,
    DateTime from,
    DateTime to,
  );
}

/// `GET /vehicles/{id}/positions?from=ISO&to=ISO` -> `[VehiclePositionModel]`
class HttpRouteHistoryRemoteDataSource implements RouteHistoryRemoteDataSource {
  const HttpRouteHistoryRemoteDataSource(this._client);
  final HttpJsonClient _client;

  @override
  Future<List<VehiclePositionModel>> fetchRoute(
    String vehicleId,
    DateTime from,
    DateTime to,
  ) async {
    final json = await _client.get(
      '/vehicles/${Uri.encodeComponent(vehicleId)}/positions',
      query: {
        'from': from.toUtc().toIso8601String(),
        'to': to.toUtc().toIso8601String(),
      },
    );
    return [
      for (final item in json as List<dynamic>)
        VehiclePositionModel.fromJson(item as Map<String, dynamic>),
    ];
  }
}
