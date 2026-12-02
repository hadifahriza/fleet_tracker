import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../simulator/simulator_providers.dart';
import '../auth/auth_providers.dart';
import '../tracking/data/datasources/not_configured_data_source.dart';
import 'data/datasources/vehicle_remote_data_source.dart';
import 'data/repositories/vehicle_repository_impl.dart';
import 'domain/entities/vehicle.dart';
import 'domain/repositories/vehicle_repository.dart';
import 'domain/usecases/get_vehicles.dart';

part 'vehicles_providers.g.dart';

// Dependency wiring for the vehicles feature.

@Riverpod(keepAlive: true)
VehicleRemoteDataSource vehicleRemoteDataSource(Ref ref) {
  final simulator = ref.watch(fleetSimulatorProvider);
  if (simulator != null) return simulator;
  final api = ref.watch(apiClientProvider);
  if (api != null) return HttpVehicleRemoteDataSource(api);
  return const NotConfiguredDataSource();
}

@Riverpod(keepAlive: true)
VehicleRepository vehicleRepository(Ref ref) =>
    VehicleRepositoryImpl(ref.watch(vehicleRemoteDataSourceProvider));

@Riverpod(keepAlive: true)
GetVehicles getVehiclesUseCase(Ref ref) =>
    GetVehicles(ref.watch(vehicleRepositoryProvider));

/// The registry, for pickers (e.g. route history).
@riverpod
Future<List<Vehicle>> vehicleList(Ref ref) async {
  final result = await ref.watch(getVehiclesUseCaseProvider)();
  return result.fold((failure) => throw failure, (vehicles) => vehicles);
}
