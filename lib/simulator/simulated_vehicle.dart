import 'dart:math';

import '../core/utils/geo.dart';
import '../features/tracking/data/models/vehicle_position_model.dart';
import 'simulation_area.dart';

enum SimMode { driving, stopped, offline }

/// Movement model for one virtual vehicle.
///
/// Deliberately simple ("random waypoint"): drive in a straight line to a
/// random point in the area, sometimes stop there for a few minutes, pick a
/// new point, repeat. Occasionally the tracker goes silent to exercise the
/// offline state. There is no road network; see docs/SIMULATOR.md.
class SimulatedVehicle {
  SimulatedVehicle({
    required this.id,
    required Random random,
    required DateTime startedAt,
    this.area = SimulationArea.jakarta,
    this.parkAtNight = false,
    SimMode initialMode = SimMode.driving,
  }) : _random = random,
       position = area.randomPoint(random),
       _battery = 55 + random.nextDouble() * 45,
       _cruiseKmh = 20 + random.nextDouble() * 40,
       mode = initialMode,
       lastReportAt = startedAt {
    _target = area.randomPoint(_random);
    heading = bearingDeg(position, _target);
    switch (initialMode) {
      case SimMode.driving:
        speedKmh = _cruiseKmh;
      case SimMode.stopped:
        _until = startedAt.add(_randomMinutes(1, 8));
      case SimMode.offline:
        // Pretend the last report was a while ago so the map shows it grey.
        lastReportAt = startedAt.subtract(_randomMinutes(6, 30));
        _until = startedAt.add(_randomMinutes(2, 10));
    }
  }

  final String id;
  final SimulationArea area;

  /// History mode: keep vehicles parked between 22:00 and 05:00 so a
  /// 24-hour replay looks like a real working day.
  final bool parkAtNight;
  final Random _random;

  GeoPoint position;
  double heading = 0;
  double speedKmh = 0;
  SimMode mode;
  DateTime lastReportAt;

  late GeoPoint _target;
  double _battery;
  final double _cruiseKmh;
  DateTime? _until;

  /// Chance per second of the tracker dropping out (~once per 4 h).
  static const _offlinePerSecond = 1 / (4 * 3600);

  /// Advances the vehicle by [dt]. Returns the sample it would report at
  /// [now], or null while offline.
  VehiclePositionModel? step(DateTime now, Duration dt) {
    final seconds = dt.inMilliseconds / 1000;
    switch (mode) {
      case SimMode.offline:
        if (now.isBefore(_until!)) return null;
        _startDriving();
      case SimMode.stopped:
        if (!_isNight(now) && !now.isBefore(_until!)) _startDriving();
      case SimMode.driving:
        if (parkAtNight && _isNight(now)) {
          _stop(now, until: now);
        } else if (_random.nextDouble() < _offlinePerSecond * seconds) {
          mode = SimMode.offline;
          speedKmh = 0;
          _until = now.add(_randomMinutes(2, 10));
          return null;
        } else {
          _drive(now, seconds);
        }
    }
    _battery -= seconds * (mode == SimMode.driving ? 0.0008 : 0.0002);
    if (_battery < 15 && mode == SimMode.stopped) _battery = 100;
    lastReportAt = now;
    return snapshot(now);
  }

  VehiclePositionModel snapshot(DateTime at) => VehiclePositionModel(
    vehicleId: id,
    lat: position.latitude,
    lng: position.longitude,
    headingDeg: heading,
    speedKmh: speedKmh,
    recordedAt: at,
    batteryPercent: _battery.clamp(0, 100).round(),
  );

  void _drive(DateTime now, double seconds) {
    // Small speed jitter so markers do not move in lockstep.
    speedKmh = (_cruiseKmh + (_random.nextDouble() - 0.5) * 10).clamp(5, 90);
    final stepKm = speedKmh * seconds / 3600;
    final remaining = haversineKm(position, _target);
    heading = bearingDeg(position, _target);
    if (stepKm >= remaining) {
      position = _target;
      // History mode stops longer (deliveries, breaks) so a replayed day
      // has a realistic mileage; live mode keeps stops short for the demo.
      if (_random.nextDouble() < (parkAtNight ? 0.7 : 0.4)) {
        final stay = parkAtNight
            ? _randomMinutes(15, 60)
            : _randomMinutes(3, 15);
        _stop(now, until: now.add(stay));
      } else {
        _target = area.randomPoint(_random);
      }
    } else {
      position = offsetKm(position, stepKm, heading);
    }
  }

  void _stop(DateTime now, {required DateTime until}) {
    mode = SimMode.stopped;
    speedKmh = 0;
    _until = until;
  }

  void _startDriving() {
    mode = SimMode.driving;
    _target = area.randomPoint(_random);
    heading = bearingDeg(position, _target);
    speedKmh = _cruiseKmh;
  }

  bool _isNight(DateTime t) => parkAtNight && (t.hour >= 22 || t.hour < 5);

  Duration _randomMinutes(int min, int max) =>
      Duration(seconds: (min * 60) + _random.nextInt((max - min) * 60 + 1));
}
