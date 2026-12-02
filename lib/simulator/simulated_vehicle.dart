import 'dart:math';

import '../core/utils/geo.dart';
import '../features/tracking/data/models/vehicle_position_model.dart';
import 'road_network.dart';

enum SimMode { driving, stopped, offline }

/// Movement model for one virtual delivery vehicle.
///
/// Vehicles drive along real Jakarta streets ([RoadNetwork]) between depots
/// and delivery stops, and wait at each stop. Two profiles:
///
/// * **live** (the map): vehicles start mid-trip all over the city and keep
///   hopping between nearby stops, with short stops so the demo stays lively.
/// * **working day** (route history): the vehicle starts the day parked at
///   its home depot, leaves in the morning for one or more delivery rounds of
///   clustered stops, and is back at the depot by evening.
///
/// The tracker occasionally goes silent (tunnels, underpasses, a flaky
/// modem); the vehicle keeps moving, it just stops reporting.
class SimulatedVehicle {
  SimulatedVehicle({
    required this.id,
    required Random random,
    required DateTime startedAt,
    required this.network,
    this.workingDay = false,
    SimMode initialMode = SimMode.driving,
  }) : _random = random,
       _home = network.homeDepotFor(id),
       _battery = 55 + random.nextDouble() * 45,
       _driverFactor = 0.85 + random.nextDouble() * 0.2,
       lastReportAt = startedAt {
    if (workingDay) {
      _parkAt(_home.id, until: _shiftStart(startedAt));
      return;
    }
    switch (initialMode) {
      case SimMode.driving:
        _startMidRoad(startedAt);
      case SimMode.stopped:
        final place = network.places[_random.nextInt(network.places.length)];
        _parkAt(place.id, until: startedAt.add(_randomMinutes(1, 8)));
      case SimMode.offline:
        _startMidRoad(startedAt);
        // Pretend the last report was a while ago so the map shows it grey.
        lastReportAt = startedAt.subtract(_randomMinutes(6, 30));
        _silentUntil = startedAt.add(_randomMinutes(2, 10));
    }
  }

  final String id;
  final RoadNetwork network;

  /// Route history profile: depot → delivery rounds → depot, parked at night.
  final bool workingDay;

  final Random _random;
  final SimPlace _home;
  final double _driverFactor;
  double _battery;

  GeoPoint position = const GeoPoint(0, 0);
  double heading = 0;
  double speedKmh = 0;
  DateTime lastReportAt;

  /// Roads still to drive; empty while parked.
  List<Road> _route = const [];
  int _roadIndex = 0;
  double _km = 0;

  /// Place the vehicle is parked at, and until when.
  int? _parkedAt;
  DateTime? _parkedUntil;

  /// Working day: stops left in the current round (the depot comes last).
  final List<int> _itinerary = [];

  DateTime? _silentUntil;

  bool get _driving => _route.isNotEmpty;

  SimMode get mode => _silentUntil != null
      ? SimMode.offline
      : (_driving ? SimMode.driving : SimMode.stopped);

  /// Chance per second of the tracker dropping out while driving
  /// (~once per 4 h).
  static const _offlinePerSecond = 1 / (4 * 3600);

  /// Advances the vehicle to [now] and returns the sample it reports, or
  /// null while the tracker is silent.
  VehiclePositionModel? step(DateTime now, Duration dt) {
    advance(now, dt);
    if (mode == SimMode.offline) return null;
    lastReportAt = now;
    return snapshot(now);
  }

  /// Moves the vehicle forward by [dt], ending at [now], in steps of at most
  /// one second so speed changes and stops are not skipped over.
  void advance(DateTime now, Duration dt) {
    var remainingMs = dt.inMilliseconds;
    var t = now.subtract(dt);
    while (remainingMs > 0) {
      final ms = min(1000, remainingMs);
      t = t.add(Duration(milliseconds: ms));
      _tick(t, ms / 1000);
      remainingMs -= ms;
    }
  }

  /// What the tracker reports: the true position plus GPS error, and a
  /// speed reading that wobbles slightly while moving. Pure (draws no random
  /// numbers), so reporting more or less often never changes the drive.
  VehiclePositionModel snapshot(DateTime at) {
    final reported = offsetKm(
      offsetKm(position, _noiseNorthM / 1000, 0),
      _noiseEastM / 1000,
      90,
    );
    return VehiclePositionModel(
      vehicleId: id,
      lat: reported.latitude,
      lng: reported.longitude,
      headingDeg: heading,
      speedKmh: speedKmh > 0 ? max(0.0, speedKmh + _speedErrorKmh) : 0,
      recordedAt: at,
      batteryPercent: _battery.clamp(0, 100).round(),
    );
  }

  // --- GPS error --------------------------------------------------------------

  /// Typical consumer GPS error under open sky, in metres per axis.
  static const _gpsErrorM = 3.0;

  /// Current GPS error. It drifts slowly rather than jumping each fix, as
  /// real receivers do, so a parked vehicle wanders a few metres.
  double _noiseNorthM = 0;
  double _noiseEastM = 0;
  double _speedErrorKmh = 0;

  void _updateGpsError(double seconds) {
    // AR(1) with a ~10 s memory that keeps the spread at [_gpsErrorM].
    final keep = exp(-seconds / 10);
    final fresh = _gpsErrorM * sqrt(1 - keep * keep);
    _noiseNorthM = _noiseNorthM * keep + _gaussian() * fresh;
    _noiseEastM = _noiseEastM * keep + _gaussian() * fresh;
    _speedErrorKmh = _gaussian() * 0.7;
  }

  /// Standard normal sample (Box–Muller).
  double _gaussian() {
    final u = 1 - _random.nextDouble();
    return sqrt(-2 * log(u)) * cos(2 * pi * _random.nextDouble());
  }

  void _tick(DateTime t, double seconds) {
    _updateGpsError(seconds);
    if (_silentUntil != null && !t.isBefore(_silentUntil!)) {
      _silentUntil = null;
    }
    if (_driving) {
      if (_silentUntil == null &&
          _random.nextDouble() < _offlinePerSecond * seconds) {
        _silentUntil = t.add(_randomMinutes(2, 10));
      }
      _drive(t, seconds);
    } else if (!t.isBefore(_parkedUntil!)) {
      _depart(t);
    }
    _battery -= seconds * (_driving ? 0.0008 : 0.0002);
    if (_battery < 15 && !_driving) _battery = 100;
  }

  void _drive(DateTime t, double seconds) {
    final road = _route[_roadIndex];
    _updateCongestion(seconds);
    final cruise =
        road.speedLimitAt(_km) * _driverFactor * trafficFactor(t) * _congestion;
    if (_redUntil != null && !t.isBefore(_redUntil!)) _redUntil = null;
    final target = _redUntil != null
        ? 0.0
        : min(
            cruise,
            max(_crawlKmh, _speedForWhatsAhead(speedKmh * seconds / 3600)),
          );
    speedKmh = target > speedKmh
        ? min(target, speedKmh + _accelKmhPerSecond * seconds)
        : max(target, speedKmh - _brakeKmhPerSecond * seconds);
    var distance = speedKmh * seconds / 3600;
    // City streets have traffic lights; toll roads (fast) do not.
    if (_redUntil == null &&
        road.speedLimitAt(_km) < 60 &&
        _random.nextDouble() < _redLightsPerKm * distance) {
      _redUntil = t.add(Duration(seconds: 15 + _random.nextInt(76)));
    }
    while (distance > 0) {
      final current = _route[_roadIndex];
      final left = current.lengthKm - _km;
      if (distance < left) {
        _km += distance;
        break;
      }
      distance -= left;
      if (_roadIndex == _route.length - 1) {
        _arrive(t, current.to);
        return;
      }
      _roadIndex++;
      _km = 0;
    }
    final current = _route[_roadIndex];
    position = current.pointAt(_km);
    heading = current.headingAt(_km);
  }

  // --- Speed changes --------------------------------------------------------

  /// ~1.2 m/s²: a loaded van pulling away.
  static const _accelKmhPerSecond = 4.3;

  /// ~2.5 m/s²: firm but normal braking.
  static const _brakeKmhPerSecond = 9.0;

  /// Lowest speed while rolling, so the vehicle always reaches the stop
  /// it is braking for.
  static const _crawlKmh = 5.0;

  /// How far ahead the driver looks for corners and the destination.
  static const _lookaheadKm = 0.15;

  /// Chance of catching a red light per km of city street.
  static const _redLightsPerKm = 0.8;

  /// Stopped at a red light (or in a jam) until then.
  DateTime? _redUntil;

  /// Fastest speed that still lets the vehicle brake in time for the
  /// corners and the destination within [_lookaheadKm]. Distances are
  /// measured from where this step ([travelKm]) will leave the vehicle, so a
  /// 1 s step cannot overshoot the braking point.
  double _speedForWhatsAhead(double travelKm) {
    var cap = double.infinity;
    var offset = -_km; // distance from the vehicle to the current road start
    for (var ri = _roadIndex; ri < _route.length; ri++) {
      final road = _route[ri];
      final first = ri == _roadIndex ? road.segmentAt(_km) + 1 : 1;
      for (var v = first; v < road.points.length; v++) {
        final ahead = offset + road.kmAtVertex(v);
        final room = max(0.0, ahead - travelKm);
        if (ahead > _lookaheadKm) return cap;
        final double cornerKmh;
        if (v < road.points.length - 1) {
          cornerKmh = _cornerSpeed(road.turnAt(v));
        } else if (ri == _route.length - 1) {
          cornerKmh = 0; // the destination
        } else {
          cornerKmh = _cornerSpeed(
            headingChange(
              road.headingAt(road.lengthKm),
              _route[ri + 1].headingAt(0),
            ),
          );
        }
        cap = min(cap, _approachSpeed(cornerKmh, room));
      }
      offset += road.lengthKm;
    }
    return cap;
  }

  static double _cornerSpeed(double turnDeg) {
    if (turnDeg < 20) return double.infinity;
    if (turnDeg < 45) return 35;
    if (turnDeg < 100) return 20;
    return 12; // U-turn or hairpin
  }

  /// Highest speed now that can still slow to [targetKmh] in [distanceKm].
  static double _approachSpeed(double targetKmh, double distanceKm) {
    if (targetKmh.isInfinite) return targetKmh;
    const brakeMs2 = _brakeKmhPerSecond / 3.6;
    final target = targetKmh / 3.6;
    return sqrt(target * target + 2 * brakeMs2 * distanceKm * 1000) * 3.6;
  }

  // --- Traffic --------------------------------------------------------------

  /// Share of free-flow speed that Jakarta traffic allows at [t]: heavy in
  /// the 07–09 and 16–19 rush hours, lighter at weekends, near free-flow at
  /// night.
  static double trafficFactor(DateTime t) {
    final h = t.hour + t.minute / 60;
    final weekend =
        t.weekday == DateTime.saturday || t.weekday == DateTime.sunday;
    if (h < 5 || h >= 22) return 0.95;
    if (weekend) return 0.75;
    if (h < 6.5) return 0.85;
    if (h < 9.5) return 0.45; // morning rush
    if (h < 16) return 0.7;
    if (h < 19.5) return 0.4; // evening rush
    return 0.7;
  }

  /// This vehicle's local traffic: drifts between a jam (0.5) and a clear
  /// stretch (1.2) around 0.9, so vehicles on the same road differ.
  double _congestion = 0.9;

  void _updateCongestion(double seconds) {
    final pull = (0.9 - _congestion) * 0.01 * seconds;
    final kick = (_random.nextDouble() - 0.5) * 0.04 * sqrt(seconds);
    _congestion = (_congestion + pull + kick).clamp(0.5, 1.2);
  }

  // --- Where to go next -----------------------------------------------------

  void _arrive(DateTime t, int placeId) {
    final place = network.places[placeId];
    if (!workingDay) {
      final stay = place.isDepot
          ? _randomMinutes(5, 20)
          : _randomMinutes(2, 10);
      _parkAt(placeId, until: t.add(stay));
      return;
    }
    if (!place.isDepot) {
      _parkAt(placeId, until: t.add(_randomMinutes(8, 30)));
      // Running late: skip the rest of the round and head home.
      if (t.hour >= 18) _itinerary.removeWhere((p) => p != _home.id);
      return;
    }
    // Back at the depot: reload for another round, or done for the day.
    if (t.hour < 14) {
      _parkAt(placeId, until: t.add(_randomMinutes(30, 60)));
    } else {
      _parkAt(placeId, until: _shiftStart(t.add(const Duration(days: 1))));
    }
  }

  void _depart(DateTime t) {
    final from = _parkedAt!;
    final int to;
    if (workingDay) {
      if (_itinerary.isEmpty) _planRound(from);
      to = _itinerary.removeAt(0);
    } else {
      to = _nextLiveDestination(from);
    }
    _setRoute(network.path(from, to));
  }

  /// Live: mostly short hops to one of the nearest stops, sometimes home.
  int _nextLiveDestination(int from) {
    if (from != _home.id && _random.nextDouble() < 0.15) return _home.id;
    final here = network.places[from].point;
    final nearby =
        [
          for (final s in network.stops)
            if (s.id != from) s,
        ]..sort(
          (a, b) =>
              haversineKm(here, a.point).compareTo(haversineKm(here, b.point)),
        );
    return nearby[_random.nextInt(min(8, nearby.length))].id;
  }

  /// Working day: 4–8 stops clustered around a random stop, visited
  /// nearest-first from the depot, then back to the depot.
  void _planRound(int depot) {
    final anchor = network.stops[_random.nextInt(network.stops.length)];
    final count = 4 + _random.nextInt(5);
    final cluster = [...network.stops]
      ..sort(
        (a, b) => haversineKm(
          anchor.point,
          a.point,
        ).compareTo(haversineKm(anchor.point, b.point)),
      );
    final remaining = cluster.take(count).toList();
    var here = network.places[depot].point;
    while (remaining.isNotEmpty) {
      remaining.sort(
        (a, b) =>
            haversineKm(here, a.point).compareTo(haversineKm(here, b.point)),
      );
      final next = remaining.removeAt(0);
      _itinerary.add(next.id);
      here = next.point;
    }
    _itinerary.add(depot);
  }

  // --- State changes ----------------------------------------------------------

  void _parkAt(int placeId, {required DateTime until}) {
    _route = const [];
    _parkedAt = placeId;
    _parkedUntil = until;
    _redUntil = null;
    speedKmh = 0;
    position = network.places[placeId].point;
  }

  void _setRoute(List<Road> route) {
    _parkedAt = null;
    _route = route;
    _roadIndex = 0;
    _km = 0;
    if (route.isNotEmpty) heading = route.first.headingAt(0);
  }

  /// Live start: somewhere along a random road, heading to its far end.
  void _startMidRoad(DateTime t) {
    final from = network.places[_random.nextInt(network.places.length)];
    final roads = network.roadsFrom(from.id);
    final road = roads[_random.nextInt(roads.length)];
    _setRoute([road]);
    _km = road.lengthKm * _random.nextDouble();
    position = road.pointAt(_km);
    heading = road.headingAt(_km);
    speedKmh = road.speedLimitAt(_km) * _driverFactor;
  }

  /// Morning departure on the day of [t]: between 06:00 and 08:00.
  DateTime _shiftStart(DateTime t) =>
      DateTime(t.year, t.month, t.day, 6).add(_randomMinutes(0, 120));

  Duration _randomMinutes(int min, int max) =>
      Duration(seconds: (min * 60) + _random.nextInt((max - min) * 60 + 1));
}
