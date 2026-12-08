import 'dart:async';

import 'package:fpdart/fpdart.dart';
import 'package:geolocator/geolocator.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/location/geolocator_location_source.dart';
import '../../../../core/utils/geo.dart';
import '../../domain/entities/device_fix.dart';
import '../../domain/repositories/driver_repositories.dart';

/// Driver mode's GPS, on top of the shared [GeolocatorLocationSource].
class DriverLocationRepositoryImpl implements DriverLocationRepository {
  const DriverLocationRepositoryImpl(
    this._source, {
    required this.notificationTitle,
    required this.notificationText,
  });

  final GeolocatorLocationSource _source;

  /// Shown in the persistent Android notification while on shift.
  final String notificationTitle;
  final String notificationText;

  @override
  Future<bool> hasBackgroundAccess() async =>
      await _source.checkPermission() == LocationPermission.always;

  @override
  Future<bool> requestBackgroundAccess() async =>
      await _source.requestPermission() == LocationPermission.always;

  @override
  Stream<Either<Failure, DeviceFix>> watchFixes() => _source
      .positionStream(
        notificationTitle: notificationTitle,
        notificationText: notificationText,
      )
      .transform(
        StreamTransformer.fromHandlers(
          handleData: (position, sink) => sink.add(Right(fixFrom(position))),
          handleError: (error, _, sink) => sink.add(Left(failureFrom(error))),
        ),
      );

  /// Platform reading → domain fix. Speed and heading are reported as
  /// negative when unknown; those become null instead of "-1 km/h".
  static DeviceFix fixFrom(Position p) => DeviceFix(
    point: GeoPoint(p.latitude, p.longitude),
    accuracyMeters: p.accuracy,
    recordedAt: p.timestamp.toLocal(),
    speedKmh: p.speed < 0 ? null : p.speed * 3.6,
    headingDeg: p.heading < 0 ? null : p.heading,
  );

  static Failure failureFrom(Object error) => switch (error) {
    LocationServiceDisabledException() =>
      const LocationServiceDisabledFailure(),
    PermissionDeniedException() => const LocationPermissionFailure(
      permanent: false,
    ),
    _ => UnexpectedFailure(error),
  };
}
