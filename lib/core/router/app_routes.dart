/// Route paths in one place so links cannot drift from the router.
abstract final class AppRoutes {
  // Signed out.
  static const login = '/login';
  static const driverLogin = '/login/driver';

  // Admin.
  static const map = '/map';
  static const history = '/history';
  static const settings = '/settings';
  static const zones = '/zones';
  static const newZone = '/zones/new';
  static const dailyReport = '/history/report';

  // Driver.
  static const drive = '/drive';
  static const driveSettings = '/drive/settings';

  static String historyFor(String vehicleId) =>
      Uri(path: history, queryParameters: {'vehicle': vehicleId}).toString();

  static String zone(String id) => '$zones/${Uri.encodeComponent(id)}';

  /// The admin's stop editor for one vehicle, over the map.
  static String assignStops(String vehicleId) =>
      '$map/stops/${Uri.encodeComponent(vehicleId)}';
}
