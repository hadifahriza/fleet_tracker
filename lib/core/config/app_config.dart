import 'package:flutter/services.dart' show appFlavor;

import 'app_flavor.dart';

/// Build-time configuration read from `--dart-define` / `--dart-define-from-file`.
///
/// Values are compile-time constants so nothing secret is ever read from a
/// file at runtime. An empty [apiBaseUrl] switches the app to the demo login,
/// which keeps the project runnable without any backend.
class AppConfig {
  const AppConfig({
    required this.flavor,
    required this.apiBaseUrl,
    required this.wsUrl,
    required this.tileUrl,
    required this.routingUrl,
    required this.demoEmail,
    required this.demoPassword,
    required this.demoDriverEmail,
    required this.demoDriverPassword,
    required this.simulatorEnabledByDefault,
    required this.simulatorVehicleCount,
    required this.locationRetentionDays,
  });

  factory AppConfig.fromEnvironment() => AppConfig(
    // Set by `flutter run/build --flavor` or pubspec `default-flavor`.
    flavor: AppFlavor.parse(appFlavor),
    apiBaseUrl: const String.fromEnvironment('API_BASE_URL'),
    wsUrl: const String.fromEnvironment('WS_URL'),
    tileUrl: const String.fromEnvironment(
      'TILE_URL',
      defaultValue: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
    ),
    routingUrl: const String.fromEnvironment(
      'ROUTING_URL',
      defaultValue: 'https://router.project-osrm.org',
    ),
    demoEmail: const String.fromEnvironment(
      'DEMO_EMAIL',
      defaultValue: 'admin@fleet.test',
    ),
    demoPassword: const String.fromEnvironment(
      'DEMO_PASSWORD',
      defaultValue: 'fleet123',
    ),
    demoDriverEmail: const String.fromEnvironment(
      'DEMO_DRIVER_EMAIL',
      defaultValue: 'driver@fleet.test',
    ),
    demoDriverPassword: const String.fromEnvironment(
      'DEMO_DRIVER_PASSWORD',
      defaultValue: 'driver123',
    ),
    simulatorEnabledByDefault: const bool.fromEnvironment(
      'SIMULATOR_ENABLED',
      defaultValue: true,
    ),
    simulatorVehicleCount: const int.fromEnvironment(
      'SIMULATOR_VEHICLE_COUNT',
      defaultValue: 50,
    ),
    locationRetentionDays: const int.fromEnvironment(
      'LOCATION_RETENTION_DAYS',
      defaultValue: 30,
    ),
  );

  /// Which environment this build targets (dev, staging, prod).
  final AppFlavor flavor;
  final String apiBaseUrl;
  final String wsUrl;

  /// Empty disables the tile layer (used by tests to avoid network calls).
  final String tileUrl;

  /// OSRM server for the driver's route to the next destination. Empty
  /// means straight lines only, and no position leaves the app for routing.
  final String routingUrl;
  final String demoEmail;
  final String demoPassword;
  final String demoDriverEmail;
  final String demoDriverPassword;
  final bool simulatorEnabledByDefault;
  final int simulatorVehicleCount;
  final int locationRetentionDays;

  bool get isDemoAuth => apiBaseUrl.isEmpty;
  bool get hasRealtimeServer => wsUrl.isNotEmpty;

  AppConfig copyWith({
    AppFlavor? flavor,
    String? tileUrl,
    String? apiBaseUrl,
    String? routingUrl,
  }) => AppConfig(
    flavor: flavor ?? this.flavor,
    apiBaseUrl: apiBaseUrl ?? this.apiBaseUrl,
    wsUrl: wsUrl,
    tileUrl: tileUrl ?? this.tileUrl,
    routingUrl: routingUrl ?? this.routingUrl,
    demoEmail: demoEmail,
    demoPassword: demoPassword,
    demoDriverEmail: demoDriverEmail,
    demoDriverPassword: demoDriverPassword,
    simulatorEnabledByDefault: simulatorEnabledByDefault,
    simulatorVehicleCount: simulatorVehicleCount,
    locationRetentionDays: locationRetentionDays,
  );
}
