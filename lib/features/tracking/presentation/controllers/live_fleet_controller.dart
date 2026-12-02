import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../vehicles/domain/entities/vehicle.dart';
import '../../domain/entities/live_vehicle.dart';
import '../../tracking_providers.dart';

part 'live_fleet_controller.g.dart';

/// Live snapshot of the whole fleet. Failures surface as `AsyncError` whose
/// error is a domain `Failure`.
@riverpod
Stream<List<LiveVehicle>> liveFleet(Ref ref) => ref
    .watch(watchLiveFleetUseCaseProvider)
    .call()
    .map((event) => event.fold((failure) => throw failure, (fleet) => fleet));

/// Count per status for the summary bar. Separate provider so the bar only
/// rebuilds when a count actually changes.
@riverpod
Map<VehicleStatus, int> fleetStatusCounts(Ref ref) {
  final fleet = ref.watch(liveFleetProvider).value ?? const [];
  final counts = {for (final s in VehicleStatus.values) s: 0};
  for (final v in fleet) {
    counts[v.status] = counts[v.status]! + 1;
  }
  return counts;
}

/// One vehicle's live state, for the detail sheet.
@riverpod
LiveVehicle? liveVehicle(Ref ref, String vehicleId) {
  final fleet = ref.watch(liveFleetProvider).value;
  if (fleet == null) return null;
  for (final v in fleet) {
    if (v.id == vehicleId) return v;
  }
  return null;
}
