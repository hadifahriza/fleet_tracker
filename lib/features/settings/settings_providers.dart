import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../core/config/app_config.dart';
import '../../core/core_providers.dart';
import 'data/datasources/settings_local_data_source.dart';
import 'data/repositories/settings_repository_impl.dart';
import 'domain/entities/app_settings.dart';
import 'domain/repositories/settings_repository.dart';
import 'domain/usecases/settings_usecases.dart';

part 'settings_providers.g.dart';

// Dependency wiring for the settings feature.

AppSettings defaultSettings(AppConfig config) => AppSettings(
  simulatorEnabled: config.simulatorEnabledByDefault,
  simulatedVehicleCount: config.simulatorVehicleCount,
  themeMode: AppThemeMode.system,
);

@Riverpod(keepAlive: true)
SettingsRepository settingsRepository(Ref ref) => SettingsRepositoryImpl(
  SettingsLocalDataSource(ref.watch(appDatabaseProvider)),
);

@Riverpod(keepAlive: true)
GetSettings getSettingsUseCase(Ref ref) =>
    GetSettings(ref.watch(settingsRepositoryProvider));

@Riverpod(keepAlive: true)
UpdateSettings updateSettingsUseCase(Ref ref) =>
    UpdateSettings(ref.watch(settingsRepositoryProvider));

/// Settings loaded before `runApp`; defaults when not overridden (tests).
@Riverpod(keepAlive: true)
AppSettings initialSettings(Ref ref) =>
    defaultSettings(ref.watch(appConfigProvider));
