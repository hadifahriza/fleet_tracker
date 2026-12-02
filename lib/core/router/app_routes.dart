/// Route paths in one place so links cannot drift from the router.
abstract final class AppRoutes {
  static const login = '/login';
  static const map = '/map';
  static const history = '/history';
  static const settings = '/settings';
  static const zones = '/zones';
  static const newZone = '/zones/new';
  static const dailyReport = '/history/report';

  static String historyFor(String vehicleId) =>
      Uri(path: history, queryParameters: {'vehicle': vehicleId}).toString();

  static String zone(String id) => '$zones/${Uri.encodeComponent(id)}';
}
