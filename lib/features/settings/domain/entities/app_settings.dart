/// User-adjustable preferences, persisted locally.
class AppSettings {
  const AppSettings({
    required this.simulatorEnabled,
    required this.simulatedVehicleCount,
    required this.themeMode,
  });

  /// When on, all fleet data comes from the in-app simulator instead of the
  /// backend. Meant for demos and development.
  final bool simulatorEnabled;
  final int simulatedVehicleCount;
  final AppThemeMode themeMode;

  AppSettings copyWith({
    bool? simulatorEnabled,
    int? simulatedVehicleCount,
    AppThemeMode? themeMode,
  }) => AppSettings(
    simulatorEnabled: simulatorEnabled ?? this.simulatorEnabled,
    simulatedVehicleCount: simulatedVehicleCount ?? this.simulatedVehicleCount,
    themeMode: themeMode ?? this.themeMode,
  );

  @override
  bool operator ==(Object other) =>
      other is AppSettings &&
      other.simulatorEnabled == simulatorEnabled &&
      other.simulatedVehicleCount == simulatedVehicleCount &&
      other.themeMode == themeMode;

  @override
  int get hashCode =>
      Object.hash(simulatorEnabled, simulatedVehicleCount, themeMode);
}

/// Pure-Dart mirror of Flutter's `ThemeMode`.
enum AppThemeMode { system, light, dark }
