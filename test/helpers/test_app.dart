import 'package:fleet_tracker/core/config/app_config.dart';
import 'package:fleet_tracker/core/core_providers.dart';
import 'package:fleet_tracker/core/theme/app_theme.dart';
import 'package:fleet_tracker/features/auth/auth_providers.dart';
import 'package:fleet_tracker/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:fleet_tracker/features/auth/data/models/session_model.dart';
import 'package:fleet_tracker/features/geofence/geofence_providers.dart';
import 'package:fleet_tracker/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:mocktail/mocktail.dart';

import 'fake_geofence_repository.dart';

class _UnusedSecureStorage extends Mock implements FlutterSecureStorage {}

/// Keeps the session in memory instead of the OS keystore.
class InMemoryAuthLocalDataSource extends AuthLocalDataSource {
  InMemoryAuthLocalDataSource() : super(_UnusedSecureStorage());

  SessionModel? stored;

  @override
  Future<void> save(SessionModel session) async => stored = session;

  @override
  Future<SessionModel?> read() async => stored;

  @override
  Future<void> clear() async => stored = null;
}

/// Config for tests: no tile layer or routing server (no network), demo login.
final testConfig = AppConfig.fromEnvironment().copyWith(
  tileUrl: '',
  routingUrl: '',
  apiBaseUrl: '',
);

List<Override> baseOverrides({
  AppConfig? config,
  FakeGeofenceRepository? geofences,
}) => [
  appConfigProvider.overrideWithValue(config ?? testConfig),
  authLocalDataSourceProvider.overrideWithValue(InMemoryAuthLocalDataSource()),
  geofenceRepositoryProvider.overrideWithValue(
    geofences ?? FakeGeofenceRepository(),
  ),
];

/// Wraps [child] with providers, theme and English localizations.
Widget testApp(
  Widget child, {
  List<Override> overrides = const [],
  FakeGeofenceRepository? geofences,
}) => ProviderScope(
  overrides: [
    ...baseOverrides(geofences: geofences),
    ...overrides,
  ],
  retry: (_, _) => null,
  child: MaterialApp(
    theme: AppTheme.light(),
    locale: const Locale('en'),
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    home: child,
  ),
);
