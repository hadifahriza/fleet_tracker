import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/utils/clock.dart';
import '../../../vehicles/domain/usecases/get_vehicles.dart';
import '../entities/live_vehicle.dart';
import '../entities/vehicle_position.dart';
import '../repositories/tracking_repository.dart';
import 'resolve_vehicle_status.dart';

/// The live map's single source of truth.
///
/// Joins the registry with the position stream and keeps the latest sample
/// per vehicle, so the UI always receives a complete snapshot rather than
/// deltas it would have to merge itself. Status is re-evaluated on every
/// batch, which is how a vehicle that stops reporting turns offline.
/// Vehicles that have never reported are left out: they have no place on the
/// map yet.
class WatchLiveFleet {
  const WatchLiveFleet({
    required GetVehicles getVehicles,
    required TrackingRepository tracking,
    ResolveVehicleStatus resolveStatus = const ResolveVehicleStatus(),
    Clock clock = systemClock,
  }) : _getVehicles = getVehicles,
       _tracking = tracking,
       _resolveStatus = resolveStatus,
       _clock = clock;

  final GetVehicles _getVehicles;
  final TrackingRepository _tracking;
  final ResolveVehicleStatus _resolveStatus;
  final Clock _clock;

  Stream<Either<Failure, List<LiveVehicle>>> call() async* {
    final registry = await _getVehicles();
    if (registry case Left(:final value)) {
      yield Left(value);
      return;
    }
    final vehicles = registry.getOrElse((_) => const []);

    final latest = <String, VehiclePosition>{};
    await for (final batch in _tracking.watchPositions()) {
      switch (batch) {
        case Left(:final value):
          yield Left(value);
        case Right(:final value):
          for (final p in value) {
            final known = latest[p.vehicleId];
            // Out-of-order delivery must not move a vehicle backwards.
            if (known == null || !p.recordedAt.isBefore(known.recordedAt)) {
              latest[p.vehicleId] = p;
            }
          }
          final now = _clock();
          yield Right([
            for (final v in vehicles)
              if (latest[v.id] case final position?)
                LiveVehicle(
                  vehicle: v,
                  position: position,
                  status: _resolveStatus(position, now),
                ),
          ]);
      }
    }
  }
}
