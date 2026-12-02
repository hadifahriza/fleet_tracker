import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/error/guard.dart';
import '../../domain/entities/app_settings.dart';
import '../../domain/repositories/settings_repository.dart';
import '../datasources/settings_local_data_source.dart';

/// Maps [AppSettings] to string key/value rows. Unknown or unparsable values
/// fall back to the defaults instead of failing.
class SettingsRepositoryImpl implements SettingsRepository {
  const SettingsRepositoryImpl(this._local);
  final SettingsLocalDataSource _local;

  static const _simulator = 'simulator_enabled';
  static const _vehicleCount = 'simulated_vehicle_count';
  static const _theme = 'theme_mode';

  @override
  Future<Either<Failure, AppSettings>> load(AppSettings defaults) => guard(
    () async {
      final raw = await _local.readAll();
      return AppSettings(
        simulatorEnabled:
            bool.tryParse(raw[_simulator] ?? '') ?? defaults.simulatorEnabled,
        simulatedVehicleCount:
            int.tryParse(raw[_vehicleCount] ?? '') ??
            defaults.simulatedVehicleCount,
        themeMode:
            AppThemeMode.values.asNameMap()[raw[_theme]] ?? defaults.themeMode,
      );
    },
  );

  @override
  Future<Either<Failure, Unit>> save(AppSettings settings) => guard(() async {
    await _local.writeAll({
      _simulator: '${settings.simulatorEnabled}',
      _vehicleCount: '${settings.simulatedVehicleCount}',
      _theme: settings.themeMode.name,
    });
    return unit;
  });
}
