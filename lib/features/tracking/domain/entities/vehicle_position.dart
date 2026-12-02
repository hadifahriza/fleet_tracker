import '../../../../core/utils/geo.dart';

/// One telemetry sample. Also the unit of route history, so live tracking and
/// replay share a single shape.
class VehiclePosition {
  const VehiclePosition({
    required this.vehicleId,
    required this.point,
    required this.headingDeg,
    required this.speedKmh,
    required this.recordedAt,
    this.batteryPercent,
  });

  final String vehicleId;
  final GeoPoint point;

  /// Degrees clockwise from north.
  final double headingDeg;
  final double speedKmh;
  final DateTime recordedAt;

  /// Tracker battery, null when the device does not report it.
  final int? batteryPercent;

  @override
  bool operator ==(Object other) =>
      other is VehiclePosition &&
      other.vehicleId == vehicleId &&
      other.point == point &&
      other.headingDeg == headingDeg &&
      other.speedKmh == speedKmh &&
      other.recordedAt == recordedAt &&
      other.batteryPercent == batteryPercent;

  @override
  int get hashCode => Object.hash(
    vehicleId,
    point,
    headingDeg,
    speedKmh,
    recordedAt,
    batteryPercent,
  );
}
