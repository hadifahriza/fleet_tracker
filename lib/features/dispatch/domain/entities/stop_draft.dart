import '../../../../core/utils/geo.dart';

/// A stop on a round the admin is editing.
///
/// [id] is the server's id for a stop that was already assigned, and null
/// for one added in this edit. Keeping the id tells the server it is the
/// same stop, so a driver who already reached it keeps the tick.
class StopDraft {
  const StopDraft({required this.name, required this.point, this.id});

  final String? id;
  final String name;
  final GeoPoint point;

  @override
  bool operator ==(Object other) =>
      other is StopDraft &&
      other.id == id &&
      other.name == name &&
      other.point == point;

  @override
  int get hashCode => Object.hash(id, name, point);
}
