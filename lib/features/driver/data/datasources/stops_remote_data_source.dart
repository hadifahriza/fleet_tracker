import '../../../../core/network/api_client.dart';
import '../models/stop_model.dart';

/// The stops the fleet assigned to a vehicle for a day, in visiting order.
/// Implemented by the REST client and by the simulator.
abstract interface class StopsRemoteDataSource {
  Future<List<StopModel>> fetchStops(String vehicleId, DateTime day);
}

/// `GET /vehicles/{id}/stops?date=YYYY-MM-DD` -> `[{id, name, lat, lng}]`.
class StopsRemoteDataSourceImpl implements StopsRemoteDataSource {
  const StopsRemoteDataSourceImpl(this._api);
  final ApiClient _api;

  @override
  Future<List<StopModel>> fetchStops(String vehicleId, DateTime day) async {
    final date =
        '${day.year.toString().padLeft(4, '0')}-'
        '${day.month.toString().padLeft(2, '0')}-'
        '${day.day.toString().padLeft(2, '0')}';
    final json = await _api.get(
      '/vehicles/${Uri.encodeComponent(vehicleId)}/stops',
      query: {'date': date},
    );
    if (json is! List) throw FormatException('Expected a list', json);
    return [
      for (final item in json) StopModel.fromJson(item as Map<String, dynamic>),
    ];
  }
}
