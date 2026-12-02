import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../features/settings/domain/entities/app_settings.dart';
import '../features/settings/presentation/controllers/settings_controller.dart';
import 'fleet_simulator.dart';

part 'simulator_providers.g.dart';

/// The running simulator, or null when the Settings toggle is off.
/// Rebuilt (fresh fleet) whenever the vehicle count changes.
@Riverpod(keepAlive: true)
FleetSimulator? fleetSimulator(Ref ref) {
  final (enabled, count) = ref.watch(
    settingsControllerProvider.select(
      (AppSettings s) => (s.simulatorEnabled, s.simulatedVehicleCount),
    ),
  );
  if (!enabled) return null;
  final simulator = FleetSimulator(vehicleCount: count);
  ref.onDispose(simulator.dispose);
  return simulator;
}
