import '../utils/geo.dart';

/// Tunable numbers in one place, each with the reason it has that value.
abstract final class AppConstants {
  /// Below this speed a vehicle counts as stationary. GPS jitter on a parked
  /// vehicle typically reports 0–2 km/h.
  static const double stationarySpeedKmh = 3;

  /// No update for this long means the vehicle is shown as offline.
  static const Duration offlineAfter = Duration(minutes: 5);

  /// Longest range a route history query may cover. Keeps a replay below
  /// ~20k points on a 30 s reporting interval.
  static const Duration maxHistoryRange = Duration(days: 7);

  /// Map starts centred on Jakarta, where the simulator drives.
  static const GeoPoint defaultMapCenter = GeoPoint(-6.2, 106.83);
  static const double defaultMapZoom = 12;

  /// Upper bound for simulated vehicles (F1 acceptance: 500 markers).
  static const int maxSimulatedVehicles = 500;

  /// A vehicle inside a geofence must be this far outside its edge before it
  /// counts as having left. Consumer GPS is typically accurate to 5–15 m, so
  /// 25 m stops edge jitter from firing repeated enter/exit pairs.
  static const double geofenceHysteresisMeters = 25;

  /// Smallest circle zone. Below this, GPS error alone could put a parked
  /// vehicle outside its own zone.
  static const double minGeofenceRadiusMeters = 10;

  /// Largest circle zone; roughly the width of greater Jakarta. Bigger zones
  /// stop being useful as enter/exit triggers.
  static const double maxGeofenceRadiusMeters = 50000;

  /// Vehicles whose routes are fetched at the same time for a daily report.
  /// Enough to load 500 vehicles in seconds, few enough not to flood the API.
  static const int reportFetchConcurrency = 6;
}
