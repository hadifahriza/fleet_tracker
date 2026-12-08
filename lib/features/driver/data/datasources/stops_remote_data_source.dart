import '../../../../core/network/api_client.dart';
import '../models/stop_model.dart';

/// The stops the fleet assigned to a vehicle for a day, in visiting order.
/// Implemented by the REST client and by the simulator.
abstract interface class StopsRemoteDataSource {
  Future<List<StopModel>> fetchStops(String vehicleId, DateTime day);

  /// Replaces the vehicle's stops for [day] with [stops], in this order.
  /// Stops that keep their id stay the same stop for a driver already on
  /// the round; stops without an id are new. Returns the saved list.
  Future<List<StopModel>> saveStops(
    String vehicleId,
    DateTime day,
    List<StopDraftModel> stops,
  );
}

/// `GET /vehicles/{id}/stops?date=YYYY-MM-DD` -> `[{id, name, lat, lng}]`,
/// and `PUT` to the same URL with `[{id?, name, lat, lng}]`.
class StopsRemoteDataSourceImpl implements StopsRemoteDataSource {
  const StopsRemoteDataSourceImpl(this._api);
  final ApiClient _api;

  @override
  Future<List<StopModel>> fetchStops(String vehicleId, DateTime day) async =>
      _decode(await _api.get(_path(vehicleId), query: _date(day)));

  @override
  Future<List<StopModel>> saveStops(
    String vehicleId,
    DateTime day,
    List<StopDraftModel> stops,
  ) async => _decode(
    await _api.put(
      _path(vehicleId),
      query: _date(day),
      body: [for (final s in stops) s.toJson()],
    ),
  );

  static String _path(String vehicleId) =>
      '/vehicles/${Uri.encodeComponent(vehicleId)}/stops';

  static Map<String, String> _date(DateTime day) => {
    'date':
        '${day.year.toString().padLeft(4, '0')}-'
        '${day.month.toString().padLeft(2, '0')}-'
        '${day.day.toString().padLeft(2, '0')}',
  };

  static List<StopModel> _decode(Object? json) {
    if (json is! List) throw FormatException('Expected a list', json);
    return [
      for (final item in json) StopModel.fromJson(item as Map<String, dynamic>),
    ];
  }
}
