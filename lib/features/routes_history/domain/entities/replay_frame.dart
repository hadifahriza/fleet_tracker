import '../../../../core/utils/geo.dart';

/// Where the replay marker is drawn at a given moment.
class ReplayFrame {
  const ReplayFrame({
    required this.point,
    required this.headingDeg,
    required this.speedKmh,
    required this.segmentIndex,
  });

  final GeoPoint point;
  final double headingDeg;
  final double speedKmh;

  /// Index of the recorded sample at or before the replay time. Lets the UI
  /// split the polyline into "already driven" and "still ahead".
  final int segmentIndex;
}
