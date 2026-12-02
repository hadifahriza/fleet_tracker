import 'dart:async';
import 'dart:math';

import '../features/routes_history/data/datasources/route_history_remote_data_source.dart';
import '../features/tracking/data/datasources/tracking_remote_data_source.dart';
import '../features/tracking/data/models/vehicle_position_model.dart';
import '../features/vehicles/data/datasources/vehicle_remote_data_source.dart';
import '../features/vehicles/data/models/vehicle_model.dart';
import 'simulated_vehicle.dart';
import 'simulation_area.dart';

/// Fake backend for demos (feature F4).
///
/// Implements the same remote data source interfaces as the real HTTP and
/// WebSocket clients, so it plugs in at the data layer and nothing above it
/// knows the difference. Production code never imports this file; only the
/// provider wiring in `tracking_providers.dart` selects it when the
/// Settings toggle is on.
class FleetSimulator
    implements
        TrackingRemoteDataSource,
        VehicleRemoteDataSource,
        RouteHistoryRemoteDataSource {
  FleetSimulator({
    required this.vehicleCount,
    this.seed = 42,
    this.tick = const Duration(seconds: 1),
    this.historySampleInterval = const Duration(seconds: 30),
    this.area = SimulationArea.jakarta,
    DateTime Function() clock = DateTime.now,
  }) : _clock = clock {
    final random = Random(seed);
    final now = _clock();
    _registry = List.generate(vehicleCount, (i) => _makeVehicle(i, random));
    _vehicles = [
      for (final v in _registry)
        SimulatedVehicle(
          id: v.id,
          random: Random(random.nextInt(1 << 31)),
          startedAt: now,
          area: area,
          initialMode: _initialMode(random),
        ),
    ];
    _lastTick = now;
  }

  final int vehicleCount;
  final int seed;
  final Duration tick;
  final Duration historySampleInterval;
  final SimulationArea area;
  final DateTime Function() _clock;

  late final List<VehicleModel> _registry;
  late final List<SimulatedVehicle> _vehicles;
  late DateTime _lastTick;
  Timer? _timer;

  late final StreamController<List<VehiclePositionModel>> _ticks =
      StreamController.broadcast(onListen: _start, onCancel: _stop);

  /// Exposed for tests: the live vehicle states.
  List<SimulatedVehicle> get vehicles => List.unmodifiable(_vehicles);

  @override
  Future<List<VehicleModel>> fetchVehicles() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return _registry;
  }

  /// First event is a full snapshot (including offline vehicles at their
  /// last known position), then one batch per [tick] with every vehicle
  /// that reported.
  @override
  Stream<List<VehiclePositionModel>> watchPositions() async* {
    yield [for (final v in _vehicles) v.snapshot(v.lastReportAt)];
    yield* _ticks.stream;
  }

  /// Advances every vehicle to "now" and returns their reports. Public so
  /// tests can drive the simulation without timers.
  List<VehiclePositionModel> advance() {
    final now = _clock();
    final dt = now.difference(_lastTick);
    _lastTick = now;
    return [for (final v in _vehicles) ?v.step(now, dt)];
  }

  /// Replays a deterministic day for [vehicleId]: same vehicle and start
  /// time always give the same track, so a replay can be compared across
  /// runs and in tests.
  @override
  Future<List<VehiclePositionModel>> fetchRoute(
    String vehicleId,
    DateTime from,
    DateTime to,
  ) async {
    final dayKey = DateTime(from.year, from.month, from.day);
    final vehicle = SimulatedVehicle(
      id: vehicleId,
      random: Random(Object.hash(seed, vehicleId, dayKey)),
      startedAt: from,
      area: area,
      parkAtNight: true,
    );
    final samples = <VehiclePositionModel>[];
    for (var t = from; !t.isAfter(to); t = t.add(historySampleInterval)) {
      if (vehicle.step(t, historySampleInterval) case final sample?) {
        samples.add(sample);
      }
    }
    return samples;
  }

  void _start() {
    _lastTick = _clock();
    _timer = Timer.periodic(tick, (_) => _ticks.add(advance()));
  }

  void _stop() {
    _timer?.cancel();
    _timer = null;
  }

  Future<void> dispose() async {
    _stop();
    await _ticks.close();
  }

  static const _types = ['Truk', 'Van', 'Pikap', 'Box'];
  static const _letters = 'ABCDEFGHJKLMNPRSTUVWXYZ';

  static VehicleModel _makeVehicle(int index, Random random) {
    final number = (index + 1).toString().padLeft(3, '0');
    final suffix = List.generate(
      3,
      (_) => _letters[random.nextInt(_letters.length)],
    ).join();
    return VehicleModel(
      id: 'V$number',
      name: '${_types[index % _types.length]} $number',
      plateNumber: 'B ${1000 + random.nextInt(9000)} $suffix',
    );
  }

  /// 70% driving, 20% parked, 10% offline at start, so every status colour
  /// is visible as soon as the map opens.
  static SimMode _initialMode(Random random) {
    final r = random.nextDouble();
    if (r < 0.7) return SimMode.driving;
    if (r < 0.9) return SimMode.stopped;
    return SimMode.offline;
  }
}
