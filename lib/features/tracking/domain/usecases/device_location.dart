import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/utils/geo.dart';
import '../entities/location_access.dart';
import '../repositories/device_location_repository.dart';

/// Reads the current permission state without prompting, so the UI can decide
/// whether to show its own explanation first.
class CheckLocationAccess {
  const CheckLocationAccess(this._repository);
  final DeviceLocationRepository _repository;

  Future<LocationAccess> call() => _repository.checkAccess();
}

/// Triggers the OS permission prompt. Call only after the user accepted the
/// in-app rationale; the OS prompt alone does not explain *why* a fleet app
/// wants location.
class RequestLocationAccess {
  const RequestLocationAccess(this._repository);
  final DeviceLocationRepository _repository;

  Future<LocationAccess> call() => _repository.requestAccess();
}

/// Returns the device position, or a failure that tells the UI which fix to
/// offer (enable GPS vs. open app settings). Never prompts by itself.
class GetDeviceLocation {
  const GetDeviceLocation(this._repository);
  final DeviceLocationRepository _repository;

  Future<Either<Failure, GeoPoint>> call() async {
    final access = await _repository.checkAccess();
    return switch (access) {
      LocationAccess.granted => _repository.currentLocation(),
      LocationAccess.serviceDisabled => const Left(
        LocationServiceDisabledFailure(),
      ),
      LocationAccess.deniedForever => const Left(
        LocationPermissionFailure(permanent: true),
      ),
      LocationAccess.notDetermined || LocationAccess.denied => const Left(
        LocationPermissionFailure(permanent: false),
      ),
    };
  }
}

/// Sends the user to the right OS screen for a location failure: app
/// permissions for a permanent denial, the GPS switch when it is off.
class OpenLocationSettings {
  const OpenLocationSettings(this._repository);
  final DeviceLocationRepository _repository;

  Future<void> call(Failure failure) => _repository.openSystemSettings(
    permission: failure is! LocationServiceDisabledFailure,
  );
}
