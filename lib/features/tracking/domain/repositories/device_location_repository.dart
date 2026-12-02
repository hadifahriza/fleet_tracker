import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/utils/geo.dart';
import '../entities/location_access.dart';

/// Location of *this* device (not of fleet vehicles).
abstract interface class DeviceLocationRepository {
  Future<LocationAccess> checkAccess();
  Future<LocationAccess> requestAccess();
  Future<Either<Failure, GeoPoint>> currentLocation();

  /// Opens the OS screen where the user can fix the problem: app
  /// permissions when [permission] is true, the GPS switch otherwise.
  Future<void> openSystemSettings({required bool permission});
}
