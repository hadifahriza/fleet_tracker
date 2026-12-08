import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../tracking/domain/entities/vehicle_position.dart';
import '../entities/device_fix.dart';
import '../entities/driver_shift.dart';
import '../entities/queued_position.dart';

/// The shift this device is on, stored locally.
abstract interface class DriverShiftRepository {
  /// The running shift, or null when the device is not in driver mode.
  Future<Either<Failure, DriverShift?>> currentShift();
  Future<Either<Failure, Unit>> saveShift(DriverShift shift);
  Future<Either<Failure, Unit>> clearShift();
}

/// Samples recorded on this device that the server has not acknowledged
/// yet. Stored locally so nothing is lost while offline or after a restart.
abstract interface class PositionQueueRepository {
  Future<Either<Failure, Unit>> enqueue(VehiclePosition position);

  /// Up to [limit] samples, oldest first.
  Future<Either<Failure, List<QueuedPosition>>> oldest(int limit);

  Future<Either<Failure, Unit>> remove(List<int> ids);
  Future<Either<Failure, int>> count();

  /// Deletes the oldest samples beyond [max]. Returns how many were dropped.
  Future<Either<Failure, int>> trimTo(int max);
}

/// Sends samples to the backend.
abstract interface class PositionUploadRepository {
  /// Uploads [positions] for one vehicle. Must be idempotent on the server
  /// (keyed by vehicle and time), because a batch whose response was lost
  /// is sent again.
  Future<Either<Failure, Unit>> upload(
    String vehicleId,
    List<VehiclePosition> positions,
  );
}

/// Continuous GPS from this device while on shift.
abstract interface class DriverLocationRepository {
  /// Whether location may be read while the app is in the background
  /// ("Allow all the time" / "Always"). Without it, driver mode still works
  /// but only while the app is open.
  Future<bool> hasBackgroundAccess();

  /// Asks for background access. Call only after the app explained why
  /// (ADR-004). Returns false when the OS needs the user to choose "Allow
  /// all the time" in system settings (Android 11+) or refused.
  Future<bool> requestBackgroundAccess();

  /// Fixes as the platform delivers them. Keeps running in the background
  /// where the platform allows it (ADR-004). Errors are delivered as
  /// `Left`, and the stream stays open.
  Stream<Either<Failure, DeviceFix>> watchFixes();
}
