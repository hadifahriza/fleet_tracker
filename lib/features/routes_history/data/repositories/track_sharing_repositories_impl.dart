import 'dart:ui' show Rect;

import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/error/guard.dart';
import '../../../../core/sharing/file_sharer.dart';
import '../../../../core/utils/share_anchor.dart';
import '../../../../core/utils/time_range.dart';
import '../../../tracking/domain/entities/vehicle_position.dart';
import '../../../vehicles/domain/entities/vehicle.dart';
import '../../domain/entities/track_export.dart';
import '../../domain/repositories/track_sharing_repositories.dart';
import '../datasources/share_link_remote_data_source.dart';
import '../track_formats.dart';

Rect? _rect(ShareAnchor? a) =>
    a == null ? null : Rect.fromLTWH(a.left, a.top, a.width, a.height);

class TrackExportRepositoryImpl implements TrackExportRepository {
  const TrackExportRepositoryImpl(this._sharer);
  final FileSharer _sharer;

  /// Like the CSV export, every error (disk full, no file sharing on this
  /// platform) means the same to the user, so all become [ExportFailure].
  @override
  Future<Either<Failure, Unit>> shareTrack(
    TrackFormat format,
    Vehicle vehicle,
    TimeRange range,
    List<VehiclePosition> points, {
    ShareAnchor? anchor,
  }) async {
    try {
      final file = TrackFormats.encode(format, vehicle, range, points);
      await _sharer.shareText(
        fileName: file.fileName,
        mimeType: file.mimeType,
        content: file.content,
        subject: '${vehicle.name} ${file.fileName}',
        origin: _rect(anchor),
      );
      return const Right(unit);
    } catch (e) {
      return Left(ExportFailure(e));
    }
  }
}

class ShareLinkRepositoryImpl implements ShareLinkRepository {
  const ShareLinkRepositoryImpl(this._remote, this._sharer);
  final ShareLinkRemoteDataSource _remote;
  final FileSharer _sharer;

  @override
  Future<Either<Failure, ShareLink>> create(
    String vehicleId,
    TimeRange range,
    Duration validFor,
  ) => guard(() => _remote.create(vehicleId, range.start, range.end, validFor));

  @override
  Future<Either<Failure, Unit>> share(
    String message, {
    ShareAnchor? anchor,
  }) async {
    try {
      await _sharer.shareMessage(message, origin: _rect(anchor));
      return const Right(unit);
    } catch (e) {
      return Left(ExportFailure(e));
    }
  }
}
