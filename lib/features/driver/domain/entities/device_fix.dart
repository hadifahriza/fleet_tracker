import '../../../../core/utils/geo.dart';

/// One reading from this device's GPS, before it is tied to a vehicle.
class DeviceFix {
  const DeviceFix({
    required this.point,
    required this.accuracyMeters,
    required this.recordedAt,
    this.speedKmh,
    this.headingDeg,
  });

  final GeoPoint point;

  /// Radius of the 68% confidence circle reported by the platform.
  final double accuracyMeters;
  final DateTime recordedAt;

  /// Null when the platform does not know (e.g. a network-based fix).
  final double? speedKmh;

  /// Degrees clockwise from north; null when unknown or standing still.
  final double? headingDeg;
}
