import '../../../../core/constants/app_constants.dart';
import '../../../vehicles/domain/entities/vehicle.dart';
import '../entities/vehicle_position.dart';

/// Turns raw telemetry into the status colour on the map.
///
/// Offline is checked first: a stale sample says nothing reliable about
/// speed. The stationary threshold absorbs GPS jitter on parked vehicles.
class ResolveVehicleStatus {
  const ResolveVehicleStatus({
    this.offlineAfter = AppConstants.offlineAfter,
    this.stationarySpeedKmh = AppConstants.stationarySpeedKmh,
  });

  final Duration offlineAfter;
  final double stationarySpeedKmh;

  VehicleStatus call(VehiclePosition latest, DateTime now) {
    if (now.difference(latest.recordedAt) > offlineAfter) {
      return VehicleStatus.offline;
    }
    return latest.speedKmh >= stationarySpeedKmh
        ? VehicleStatus.moving
        : VehicleStatus.idle;
  }
}
