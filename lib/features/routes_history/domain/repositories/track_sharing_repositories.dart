import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/utils/share_anchor.dart';
import '../../../../core/utils/time_range.dart';
import '../../../tracking/domain/entities/vehicle_position.dart';
import '../../../vehicles/domain/entities/vehicle.dart';
import '../entities/track_export.dart';

abstract interface class TrackExportRepository {
  /// Writes [points] as a [format] file and opens the system share sheet.
  /// Closing the sheet without picking a target is not a failure.
  Future<Either<Failure, Unit>> shareTrack(
    TrackFormat format,
    Vehicle vehicle,
    TimeRange range,
    List<VehiclePosition> points, {
    ShareAnchor? anchor,
  });
}

/// Time-limited links made by the fleet server. Only available with a real
/// backend: the link points at a page the server hosts.
abstract interface class ShareLinkRepository {
  Future<Either<Failure, ShareLink>> create(
    String vehicleId,
    TimeRange range,
    Duration validFor,
  );

  /// Opens the system share sheet with [message] (the link and a line of
  /// context).
  Future<Either<Failure, Unit>> share(String message, {ShareAnchor? anchor});
}
