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
}
