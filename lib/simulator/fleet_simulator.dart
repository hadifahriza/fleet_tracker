import 'dart:async';
import 'dart:math';

import '../core/utils/geo.dart';
import '../features/driver/data/datasources/position_upload_remote_data_source.dart';
import '../features/driver/data/datasources/stops_remote_data_source.dart';
import '../features/driver/data/models/stop_model.dart';
import '../features/routes_history/data/datasources/route_history_remote_data_source.dart';
import '../features/tracking/data/datasources/tracking_remote_data_source.dart';
import '../features/tracking/data/models/vehicle_position_model.dart';
import '../features/vehicles/data/datasources/vehicle_remote_data_source.dart';
import '../features/vehicles/data/models/vehicle_model.dart';
import 'road_network.dart';
import 'simulated_vehicle.dart';

/// Fake backend for demos (feature F4).
///
/// Implements the same remote data source interfaces as the real HTTP and
/// WebSocket clients, so it plugs in at the data layer and nothing above it
/// knows the difference. Production code never imports this file; only the
/// provider wiring in `tracking_providers.dart` selects it when the
/// Settings toggle is on.
///
/// It also accepts driver-mode uploads: a phone reporting as one of the
/// simulated vehicles takes that vehicle over on the live map and in its
/// history from the first upload on, so driver mode can be demoed without
/// a backend. It also hands out each vehicle's stops for the day, so a
/// driver has a round to follow.
class FleetSimulator
    implements
        TrackingRemoteDataSource,
        VehicleRemoteDataSource,
        RouteHistoryRemoteDataSource,
        PositionUploadRemoteDataSource,
        StopsRemoteDataSource {
  FleetSimulator({
    required this.vehicleCount,
    this.seed = 42,
    this.tick = const Duration(seconds: 1),
    this.historySampleInterval = const Duration(seconds: 30),
    RoadNetwork? network,
    DateTime Function() clock = DateTime.now,
  }) : network = network ?? RoadNetwork.jakarta,
       _clock = clock {
    final random = Random(seed);
    final now = _clock();
    _registry = List.generate(vehicleCount, (i) => _makeVehicle(i, random));
    _vehicles = [
      for (final v in _registry)
        SimulatedVehicle(
          id: v.id,
          random: Random(random.nextInt(1 << 31)),
          startedAt: now,
          network: this.network,
          initialMode: _initialMode(random),
        ),
    ];
    _lastTick = now;
  }

  final int vehicleCount;
  final int seed;
  final Duration tick;
  final Duration historySampleInterval;
  final RoadNetwork network;
  final DateTime Function() _clock;

  late final List<VehicleModel> _registry;
  late final List<SimulatedVehicle> _vehicles;
  late DateTime _lastTick;
  Timer? _timer;

  /// Driver-mode uploads per vehicle, sorted by time. A vehicle in here is
  /// driven by a real device and no longer simulated live.
  final _uploaded = <String, List<VehiclePositionModel>>{};

  /// Rounds an admin assigned, by `vehicleId|yyyy-m-d`. They replace the
  /// generated delivery round for that vehicle and day.
  final _assigned = <String, List<StopModel>>{};
  var _nextStopId = 0;

  static String _roundKey(String vehicleId, DateTime day) =>
      '$vehicleId|${day.year}-${day.month}-${day.day}';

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
    yield [
      for (final v in _vehicles)
        _uploaded[v.id]?.last ?? v.snapshot(v.lastReportAt),
    ];
    yield* _ticks.stream;
  }

  /// Advances every vehicle to "now" and returns their reports. Public so
  /// tests can drive the simulation without timers. Vehicles driven by a
  /// device are skipped; their positions arrive through [uploadPositions].
  List<VehiclePositionModel> advance() {
    final now = _clock();
    final dt = now.difference(_lastTick);
    _lastTick = now;
    return [
      for (final v in _vehicles)
        if (!_uploaded.containsKey(v.id)) ?v.step(now, dt),
    ];
  }

  /// Stores a driver-mode batch and shows it on the live map right away.
  /// Duplicates (same vehicle and time) are ignored, like a real server.
  @override
  Future<void> uploadPositions(
    String vehicleId,
    List<VehiclePositionModel> positions,
  ) async {
    await Future<void>.delayed(const Duration(milliseconds: 150));
    final stored = _uploaded[vehicleId] ??= [];
    final known = {for (final p in stored) p.recordedAt};
    final fresh = [
      for (final p in positions)
        if (known.add(p.recordedAt)) p.copyWith(vehicleId: vehicleId),
    ];
    if (fresh.isEmpty) return;
    stored
      ..addAll(fresh)
      ..sort((a, b) => a.recordedAt.compareTo(b.recordedAt));
    if (!_ticks.isClosed) _ticks.add(fresh);
  }

  /// A delivery round for [vehicleId] on [day]: 5–8 stops clustered around
  /// one area, visited nearest-first from the vehicle's home depot, then
  /// back to the depot. The same vehicle and day always get the same round,
  /// unless an admin assigned one with [saveStops].
  @override
  Future<List<StopModel>> fetchStops(String vehicleId, DateTime day) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    if (_assigned[_roundKey(vehicleId, day)] case final round?) return round;
    final random = Random(
      Object.hash(seed, vehicleId, day.year, day.month, day.day, 'stops'),
    );
    final depot = network.homeDepotFor(vehicleId);
    final anchor = network.stops[random.nextInt(network.stops.length)];
    final remaining =
        ([...network.stops]..sort(
              (a, b) => haversineKm(
                anchor.point,
                a.point,
              ).compareTo(haversineKm(anchor.point, b.point)),
            ))
            .take(5 + random.nextInt(4))
            .toList();
    final round = <SimPlace>[];
    var here = depot.point;
    while (remaining.isNotEmpty) {
      remaining.sort(
        (a, b) =>
            haversineKm(here, a.point).compareTo(haversineKm(here, b.point)),
      );
      final next = remaining.removeAt(0);
      round.add(next);
      here = next.point;
    }
    return [
      for (final p in [...round, depot])
        StopModel(
          id: 'place-${p.id}',
          name: p.name,
          lat: p.point.latitude,
          lng: p.point.longitude,
        ),
    ];
  }

  /// Keeps an admin's round in memory: ids are kept, new stops get one.
  @override
  Future<List<StopModel>> saveStops(
    String vehicleId,
    DateTime day,
    List<StopDraftModel> stops,
  ) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    final saved = [
      for (final s in stops)
        StopModel(
          id: s.id ?? 'admin-${++_nextStopId}',
          name: s.name,
          lat: s.lat,
          lng: s.lng,
        ),
    ];
    _assigned[_roundKey(vehicleId, day)] = saved;
    return saved;
  }

  /// Replays deterministic working days for [vehicleId]. Each calendar day
  /// is simulated from midnight with its own seed, so the same vehicle and
  /// day always give the same track, whatever range is asked for.
  @override
  Future<List<VehiclePositionModel>> fetchRoute(
    String vehicleId,
    DateTime from,
    DateTime to,
  ) async {
    final samples = <VehiclePositionModel>[];
    for (
      var day = DateTime(from.year, from.month, from.day);
      !day.isAfter(to);
      day = DateTime(day.year, day.month, day.day + 1)
    ) {
      _replayDay(vehicleId, day, from, to, samples);
    }
    // From the first upload on, the device's real track replaces the
    // simulated one.
    final uploaded = _uploaded[vehicleId];
    if (uploaded == null) return samples;
    final takeover = uploaded.first.recordedAt;
    return [
      for (final s in samples)
        if (s.recordedAt.isBefore(takeover)) s,
      for (final u in uploaded)
        if (!u.recordedAt.isBefore(from) && !u.recordedAt.isAfter(to)) u,
    ];
  }

  /// Physics step for history; the vehicle sub-steps further internally.
  static const _historyStep = Duration(seconds: 2);

  /// Heading change that triggers an extra history fix.
  static const _cornerReportDeg = 30.0;

  void _replayDay(
    String vehicleId,
    DateTime day,
    DateTime from,
    DateTime to,
    List<VehiclePositionModel> into,
  ) {
    final nextDay = DateTime(day.year, day.month, day.day + 1);
    final vehicle = SimulatedVehicle(
      id: vehicleId,
      random: Random(Object.hash(seed, vehicleId, day)),
      startedAt: day,
      network: network,
      workingDay: true,
    );
    DateTime? lastReport;
    var lastHeading = 0.0;
    var lastMode = SimMode.stopped;
    for (
      var t = day;
      t.isBefore(nextDay) && !t.isAfter(to);
      t = t.add(_historyStep)
    ) {
      if (t != day) vehicle.advance(t, _historyStep);
      final mode = vehicle.mode;
      if (mode == SimMode.offline) continue;
      // Like real trackers: a fix every interval, plus one at each corner
      // and when the vehicle sets off or parks, so the replayed track
      // follows the street instead of cutting across blocks.
      final due =
          lastReport == null ||
          t.difference(lastReport) >= historySampleInterval ||
          mode != lastMode ||
          (mode == SimMode.driving &&
              headingChange(lastHeading, vehicle.heading) >= _cornerReportDeg);
      if (!due) continue;
      // Report times follow the day, not the query, so any sub-range is an
      // exact slice of the full day.
      lastReport = t;
      lastHeading = vehicle.heading;
      lastMode = mode;
      if (!t.isBefore(from)) into.add(vehicle.snapshot(t));
    }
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
