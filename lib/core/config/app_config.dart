/// Build-time configuration read from `--dart-define` / `--dart-define-from-file`.
///
/// Values are compile-time constants so nothing secret is ever read from a
/// file at runtime. An empty [apiBaseUrl] switches the app to the demo login,
/// which keeps the project runnable without any backend.
class AppConfig {
  const AppConfig({
    required this.apiBaseUrl,
    required this.wsUrl,
    required this.tileUrl,
    required this.demoEmail,
    required this.demoPassword,
    required this.simulatorEnabledByDefault,
    required this.simulatorVehicleCount,
    required this.locationRetentionDays,
  });

  factory AppConfig.fromEnvironment() => const AppConfig(
    apiBaseUrl: String.fromEnvironment('API_BASE_URL'),
    wsUrl: String.fromEnvironment('WS_URL'),
    tileUrl: String.fromEnvironment(
      'TILE_URL',
      defaultValue: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
    ),
    demoEmail: String.fromEnvironment(
      'DEMO_EMAIL',
      defaultValue: 'admin@fleet.test',
    ),
    demoPassword: String.fromEnvironment(
      'DEMO_PASSWORD',
      defaultValue: 'fleet123',
    ),
    simulatorEnabledByDefault: bool.fromEnvironment(
      'SIMULATOR_ENABLED',
      defaultValue: true,
    ),
    simulatorVehicleCount: int.fromEnvironment(
      'SIMULATOR_VEHICLE_COUNT',
      defaultValue: 50,
    ),
    locationRetentionDays: int.fromEnvironment(
      'LOCATION_RETENTION_DAYS',
      defaultValue: 30,
    ),
  );

  final String apiBaseUrl;
  final String wsUrl;

  /// Empty disables the tile layer (used by tests to avoid network calls).
  final String tileUrl;
  final String demoEmail;
  final String demoPassword;
  final bool simulatorEnabledByDefault;
  final int simulatorVehicleCount;
  final int locationRetentionDays;

  bool get isDemoAuth => apiBaseUrl.isEmpty;
  bool get hasRealtimeServer => wsUrl.isNotEmpty;

  AppConfig copyWith({String? tileUrl, String? apiBaseUrl}) => AppConfig(
    apiBaseUrl: apiBaseUrl ?? this.apiBaseUrl,
    wsUrl: wsUrl,
    tileUrl: tileUrl ?? this.tileUrl,
    demoEmail: demoEmail,
    demoPassword: demoPassword,
    simulatorEnabledByDefault: simulatorEnabledByDefault,
    simulatorVehicleCount: simulatorVehicleCount,
    locationRetentionDays: locationRetentionDays,
  );
}
