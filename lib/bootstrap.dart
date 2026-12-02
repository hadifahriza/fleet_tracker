import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;

import 'core/core_providers.dart';
import 'core/database/app_database.dart';
import 'features/auth/auth_providers.dart';
import 'features/routes_history/routes_history_providers.dart';
import 'features/settings/settings_providers.dart';

/// Everything that must be ready before the first frame: the database,
/// persisted settings and the stored session. Loading them up front means
/// the router and theme never flash a wrong state.
///
/// Returns the overrides for the app's `ProviderScope`.
Future<List<Override>> bootstrap() async {
  final db = AppDatabase();
  final boot = ProviderContainer(
    overrides: [appDatabaseProvider.overrideWithValue(db)],
  );
  try {
    final config = boot.read(appConfigProvider);
    final settings = await boot.read(getSettingsUseCaseProvider)(
      defaultSettings(config),
    );
    final session = await boot.read(getCurrentSessionUseCaseProvider)();

    // Privacy: drop cached location history past the retention window.
    final purged = await boot.read(applyRetentionPolicyUseCaseProvider)();
    purged.match(
      (failure) => debugPrint('Retention cleanup failed: $failure'),
      (count) => count > 0 ? debugPrint('Purged $count old samples') : null,
    );

    return [
      appDatabaseProvider.overrideWithValue(db),
      initialSettingsProvider.overrideWithValue(settings),
      initialSessionProvider.overrideWithValue(session.getOrElse((_) => null)),
    ];
  } finally {
    boot.dispose();
  }
}
