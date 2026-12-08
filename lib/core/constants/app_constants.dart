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

  /// Driver mode: fixes less accurate than this are dropped. Indoors and
  /// under flyovers phones report 100 m+, which would draw zig-zags.
  static const double driverMaxFixAccuracyMeters = 50;

  /// Driver mode: never keep two fixes closer together than this.
  static const Duration driverMinFixInterval = Duration(seconds: 5);

  /// Driver mode: keep a fix once the vehicle has moved this far...
  static const double driverMinFixDistanceMeters = 25;

  /// ...or turned this much, so corners stay sharp on the map.
  static const double driverMinHeadingChangeDeg = 30;

  /// Driver mode: keep at least one fix this often, even when parked, so a
  /// parked vehicle is not shown as offline (which happens after 5 min).
  /// Matches the 30 s spacing of route history.
  static const Duration driverHeartbeat = Duration(seconds: 30);

  /// Samples sent per upload request.
  static const int driverUploadBatchSize = 100;

  /// Offline queue limit: 7 days of 30 s heartbeats. Beyond it the oldest
  /// samples are dropped, so a phone offline for weeks cannot fill its disk.
  static const int driverQueueLimit = 7 * 24 * 120;

  /// Wait before the first live-map reconnect; doubles on each failure.
  /// Short, because an admin is looking at the map right now.
  static const Duration realtimeReconnectBase = Duration(seconds: 1);

  /// Longest wait between live-map reconnects.
  static const Duration realtimeReconnectMax = Duration(seconds: 30);

  /// Wait before the first upload retry; doubles on each failure.
  static const Duration uploadRetryBase = Duration(seconds: 5);

  /// Longest wait between upload retries.
  static const Duration uploadRetryMax = Duration(minutes: 5);

  /// How often driver mode tries to send its queue. Uploading every fix
  /// would keep the radio awake; 15 s keeps the live map fresh (a vehicle
  /// shows as offline only after 5 min) at a fraction of the battery.
  static const Duration driverFlushInterval = Duration(seconds: 15);

  /// A driver within this distance of a destination has reached it. Wider
  /// than GPS error (accepted fixes are within 50 m) plus a car park.
  static const double driverArrivalRadiusMeters = 75;

  /// The route to the next destination is planned again once the driver is
  /// this far from where it was planned...
  static const double driverRerouteDistanceMeters = 250;

  /// ...but not more often than this, to spare the routing server.
  static const Duration driverRerouteMinInterval = Duration(seconds: 30);

  /// Most stops an admin can assign to one vehicle for one day.
  static const int maxStopsPerRound = 50;

  /// Speed used to estimate the time of a straight-line route when road
  /// routing is unavailable: a typical Jakarta average including traffic.
  static const double straightLineSpeedKmh = 25;
}
