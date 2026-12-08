import '../../../../core/network/api_client.dart';
import '../../../../core/utils/geo.dart';
import '../../domain/entities/route_plan.dart';

/// Road routing through an OSRM server (`ROUTING_URL`): the public demo
/// server in dev, a self-hosted one in production (ADR-016).
///
/// `GET /route/v1/driving/{lng},{lat};{lng},{lat}?overview=full&geometries=geojson`
class OsrmRoutingDataSource {
  const OsrmRoutingDataSource(this._api);
  final ApiClient _api;

  /// Throws [FormatException] when OSRM finds no route or answers in an
  /// unexpected shape; network errors come from [ApiClient].
  Future<RoutePlan> route(GeoPoint from, GeoPoint to) async {
    String coord(GeoPoint p) => '${p.longitude},${p.latitude}';
    final json = await _api.get(
      '/route/v1/driving/${coord(from)};${coord(to)}',
      query: const {'overview': 'full', 'geometries': 'geojson'},
    );
    return parse(json);
  }

  static RoutePlan parse(Object? json) {
    if (json is! Map<String, dynamic> || json['code'] != 'Ok') {
      throw FormatException('No route', json);
    }
    final routes = json['routes'];
    if (routes is! List || routes.isEmpty) {
      throw FormatException('No route', json);
    }
    final route = routes.first as Map<String, dynamic>;
    final coordinates =
        (route['geometry'] as Map<String, dynamic>)['coordinates'] as List;
    return RoutePlan(
      points: [
        for (final c in coordinates.cast<List<dynamic>>())
          // GeoJSON is [longitude, latitude].
          GeoPoint((c[1] as num).toDouble(), (c[0] as num).toDouble()),
      ],
      distanceMeters: (route['distance'] as num).toDouble(),
      duration: Duration(seconds: (route['duration'] as num).round()),
      followsRoads: true,
    );
  }
}
