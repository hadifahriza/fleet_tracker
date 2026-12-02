import '../../../../core/network/http_json_client.dart';
import '../models/vehicle_model.dart';

abstract interface class VehicleRemoteDataSource {
  Future<List<VehicleModel>> fetchVehicles();
}

/// `GET /vehicles` -> `[VehicleModel, ...]`
class HttpVehicleRemoteDataSource implements VehicleRemoteDataSource {
  const HttpVehicleRemoteDataSource(this._client);
  final HttpJsonClient _client;

  @override
  Future<List<VehicleModel>> fetchVehicles() async {
    final json = await _client.get('/vehicles');
    return [
      for (final item in json as List<dynamic>)
        VehicleModel.fromJson(item as Map<String, dynamic>),
    ];
  }
}
