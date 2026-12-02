import 'package:fpdart/fpdart.dart';
import 'package:geolocator/geolocator.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/error/guard.dart';
import '../../../../core/location/geolocator_location_source.dart';
import '../../../../core/utils/geo.dart';
import '../../domain/entities/location_access.dart';
import '../../domain/repositories/device_location_repository.dart';

class DeviceLocationRepositoryImpl implements DeviceLocationRepository {
  const DeviceLocationRepositoryImpl(this._source);
  final GeolocatorLocationSource _source;

  @override
  Future<LocationAccess> checkAccess() async {
    if (!await _source.isServiceEnabled()) {
      return LocationAccess.serviceDisabled;
    }
    return _map(await _source.checkPermission());
  }

  @override
  Future<LocationAccess> requestAccess() async {
    if (!await _source.isServiceEnabled()) {
      return LocationAccess.serviceDisabled;
    }
    return _map(await _source.requestPermission());
  }

  @override
  Future<Either<Failure, GeoPoint>> currentLocation() =>
      guard(_source.currentPosition);

  @override
  Future<void> openSystemSettings({required bool permission}) async {
    if (permission) {
      await _source.openAppSettings();
    } else {
      await _source.openLocationSettings();
    }
  }

  static LocationAccess _map(LocationPermission p) => switch (p) {
    LocationPermission.always ||
    LocationPermission.whileInUse => LocationAccess.granted,
    LocationPermission.denied => LocationAccess.notDetermined,
    LocationPermission.deniedForever => LocationAccess.deniedForever,
    LocationPermission.unableToDetermine => LocationAccess.notDetermined,
  };
}
