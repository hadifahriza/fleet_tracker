import '../../../../core/utils/geo.dart';

/// A place the driver should go during the shift.
class Destination {
  const Destination({
    required this.id,
    required this.name,
    required this.point,
    required this.isOwn,
    this.arrivedAt,
  });

  /// `a:<server id>` for assigned stops, `o:<local id>` for the driver's own.
  final String id;
  final String name;
  final GeoPoint point;

  /// Added by the driver on this phone, rather than assigned by the fleet.
  final bool isOwn;

  /// When the driver reached it (automatically or with "Arrived").
  final DateTime? arrivedAt;

  bool get isDone => arrivedAt != null;

  @override
  bool operator ==(Object other) =>
      other is Destination &&
      other.id == id &&
      other.name == name &&
      other.point == point &&
      other.isOwn == isOwn &&
      other.arrivedAt == arrivedAt;

  @override
  int get hashCode => Object.hash(id, name, point, isOwn, arrivedAt);
}

/// A stop the fleet assigned to a vehicle for a day, as the server sends it.
class AssignedStop {
  const AssignedStop({
    required this.id,
    required this.name,
    required this.point,
  });

  final String id;
  final String name;
  final GeoPoint point;
}
