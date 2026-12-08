import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/utils/share_anchor.dart';
import '../../../../core/utils/time_range.dart';
import '../../../vehicles/domain/entities/vehicle.dart';
import '../entities/route_history.dart';
import '../entities/track_export.dart';
import '../repositories/track_sharing_repositories.dart';

/// Shares the track on screen as a GPX or GeoJSON file.
///
/// Exports exactly what the replay shows (same vehicle, range and points),
/// so the file and the screen never disagree. An empty track is refused: a
/// file with no points opens as nothing in every tool.
class ExportTrack {
  const ExportTrack(this._repository);
  final TrackExportRepository _repository;

  Future<Either<Failure, Unit>> call(
    TrackFormat format,
    Vehicle vehicle,
    TimeRange range,
    RouteHistory route, {
    ShareAnchor? anchor,
  }) {
    if (route.isEmpty) {
      return Future.value(
        const Left(ValidationFailure(ValidationIssue.emptyTrack)),
      );
    }
    return _repository.shareTrack(
      format,
      vehicle,
      range,
      route.points,
      anchor: anchor,
    );
  }
}

/// Asks the fleet server for a read-only link to a vehicle's route that
/// stops working after [ShareLinkValidity].
class CreateShareLink {
  const CreateShareLink(this._repository);
  final ShareLinkRepository _repository;

  Future<Either<Failure, ShareLink>> call(
    String vehicleId,
    TimeRange range,
    ShareLinkValidity validity,
  ) {
    if (!range.end.isAfter(range.start)) {
      return Future.value(
        const Left(ValidationFailure(ValidationIssue.invalidTimeRange)),
      );
    }
    return _repository.create(vehicleId, range, validity.duration);
  }
}

/// Opens the share sheet with a link's message.
class ShareLinkMessage {
  const ShareLinkMessage(this._repository);
  final ShareLinkRepository _repository;

  Future<Either<Failure, Unit>> call(String message, {ShareAnchor? anchor}) =>
      _repository.share(message, anchor: anchor);
}
