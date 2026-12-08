import '../../../../core/utils/geo.dart';
import '../../domain/entities/destination.dart';

/// One item of `GET /vehicles/{id}/stops`: `{id, name, lat, lng}`.
class StopModel {
  const StopModel({
    required this.id,
    required this.name,
    required this.lat,
    required this.lng,
  });

  /// Throws [FormatException] for a malformed item.
  factory StopModel.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final name = json['name'];
    final lat = json['lat'];
    final lng = json['lng'];
    if (id is! String || name is! String || lat is! num || lng is! num) {
      throw FormatException('Malformed stop', json);
    }
    return StopModel(
      id: id,
      name: name,
      lat: lat.toDouble(),
      lng: lng.toDouble(),
    );
  }

  final String id;
  final String name;
  final double lat;
  final double lng;

  AssignedStop toEntity() =>
      AssignedStop(id: id, name: name, point: GeoPoint(lat, lng));
}

/// One item of `PUT /vehicles/{id}/stops`: `{id?, name, lat, lng}`. No id
/// means a new stop; the server gives it one.
class StopDraftModel {
  const StopDraftModel({
    required this.name,
    required this.lat,
    required this.lng,
    this.id,
  });

  final String? id;
  final String name;
  final double lat;
  final double lng;

  Map<String, Object> toJson() => {
    'id': ?id,
    'name': name,
    'lat': lat,
    'lng': lng,
  };
}
