import 'package:fleet_tracker/core/utils/geo.dart';
import 'package:fleet_tracker/features/auth/domain/entities/user_session.dart';
import 'package:fleet_tracker/features/tracking/domain/entities/vehicle_position.dart';
import 'package:fleet_tracker/features/vehicles/domain/entities/vehicle.dart';

final t0 = DateTime(2026, 3, 2, 8);

const truck = Vehicle(id: 'V001', name: 'Truk 001', plateNumber: 'B 1234 ABC');
const van = Vehicle(id: 'V002', name: 'Van 002', plateNumber: 'B 5678 DEF');

VehiclePosition pos({
  String vehicleId = 'V001',
  double lat = -6.2,
  double lng = 106.8,
  double heading = 0,
  double speed = 0,
  DateTime? at,
  int? battery = 80,
}) => VehiclePosition(
  vehicleId: vehicleId,
  point: GeoPoint(lat, lng),
  headingDeg: heading,
  speedKmh: speed,
  recordedAt: at ?? t0,
  batteryPercent: battery,
);

/// A synthetic track: one sample every [interval], driving north at
/// [speed] km/h (or standing still when speed < 3), starting at [start].
List<VehiclePosition> track({
  required DateTime start,
  required Duration duration,
  required double speed,
  Duration interval = const Duration(seconds: 30),
  double startLat = -6.2,
}) {
  final samples = <VehiclePosition>[];
  var lat = startLat;
  for (var t = Duration.zero; t < duration; t += interval) {
    samples.add(pos(lat: lat, speed: speed, at: start.add(t)));
    // km per interval -> degrees latitude.
    lat += speed * interval.inSeconds / 3600 / 111.32;
  }
  return samples;
}

/// A continuous track made of legs of (duration, speed); each leg starts
/// where the previous one ended, both in time and in space.
List<VehiclePosition> journey(
  List<(Duration, double)> legs, {
  DateTime? start,
  Duration interval = const Duration(seconds: 30),
}) {
  final samples = <VehiclePosition>[];
  var at = start ?? t0;
  var lat = -6.2;
  for (final (duration, speed) in legs) {
    final leg = track(
      start: at,
      duration: duration,
      speed: speed,
      interval: interval,
      startLat: lat,
    );
    samples.addAll(leg);
    at = at.add(duration);
    lat = leg.last.point.latitude + speed * interval.inSeconds / 3600 / 111.32;
  }
  return samples;
}

final adminSession = UserSession(
  userId: 'demo-admin',
  email: 'admin@fleet.test',
  displayName: 'Fleet Admin',
  role: UserRole.admin,
  expiresAt: DateTime(2100),
);

final driverSession = UserSession(
  userId: 'demo-driver',
  email: 'driver@fleet.test',
  displayName: 'Demo Driver',
  role: UserRole.driver,
  expiresAt: DateTime(2100),
);
