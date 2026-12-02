import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

/// Cached position samples used for offline route history.
@TableIndex(name: 'position_samples_recorded_at', columns: {#recordedAt})
class PositionSamples extends Table {
  TextColumn get vehicleId => text()();
  RealColumn get latitude => real()();
  RealColumn get longitude => real()();
  RealColumn get headingDeg => real()();
  RealColumn get speedKmh => real()();
  IntColumn get batteryPercent => integer().nullable()();
  DateTimeColumn get recordedAt => dateTime()();

  /// One sample per vehicle per instant makes re-caching the same range
  /// idempotent (insert-or-replace).
  @override
  Set<Column<Object>> get primaryKey => {vehicleId, recordedAt};
}

/// Simple key/value store for user settings.
class SettingEntries extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}

/// The app's single SQLite database (via Drift). See docs/DECISIONS.md
/// ADR-003 for why Drift over Hive/Isar/shared_preferences.
@DriftDatabase(tables: [PositionSamples, SettingEntries])
class AppDatabase extends _$AppDatabase {
  /// Pass an in-memory executor in tests.
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'fleet_tracker'));

  @override
  int get schemaVersion => 1;
}
