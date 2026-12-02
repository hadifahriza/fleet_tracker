import '../../../../core/utils/geo.dart';
import '../../../tracking/domain/entities/vehicle_position.dart';
import '../entities/replay_frame.dart';

/// Computes the replay marker position for an arbitrary moment.
///
/// Samples arrive every few seconds; drawing only those would make the
/// marker jump. Interpolating between the two surrounding samples gives a
/// smooth animation at any playback speed. Binary search keeps this
/// O(log n), so a 24-hour track (~3k–20k points) still renders at 60 fps.
class InterpolateReplayFrame {
  const InterpolateReplayFrame();

  /// [points] must be sorted by `recordedAt` and non-empty. Times outside
  /// the track clamp to the first/last sample.
  ReplayFrame call(List<VehiclePosition> points, DateTime at) {
    assert(points.isNotEmpty, 'Cannot replay an empty track');
    final first = points.first;
    final last = points.last;
    if (!at.isAfter(first.recordedAt)) return _frameAt(first, 0);
    if (!at.isBefore(last.recordedAt)) {
      return _frameAt(last, points.length - 1);
    }

    // Largest index whose sample is at or before `at`.
    var lo = 0;
    var hi = points.length - 1;
    while (lo < hi) {
      final mid = (lo + hi + 1) >> 1;
      if (points[mid].recordedAt.isAfter(at)) {
        hi = mid - 1;
      } else {
        lo = mid;
      }
    }
    final a = points[lo];
    final b = points[lo + 1];
    final span = b.recordedAt.difference(a.recordedAt).inMicroseconds;
    final t = span == 0
        ? 0.0
        : at.difference(a.recordedAt).inMicroseconds / span;
    return ReplayFrame(
      point: lerpGeo(a.point, b.point, t),
      headingDeg: lerpHeading(a.headingDeg, b.headingDeg, t),
      speedKmh: a.speedKmh + (b.speedKmh - a.speedKmh) * t,
      segmentIndex: lo,
    );
  }

  ReplayFrame _frameAt(VehiclePosition p, int index) => ReplayFrame(
    point: p.point,
    headingDeg: p.headingDeg,
    speedKmh: p.speedKmh,
    segmentIndex: index,
  );
}
