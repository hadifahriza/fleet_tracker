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

/// Geofence zones (F5). One table for both shapes: a circle fills the
/// centre/radius columns, a polygon fills [verticesJson].
@DataClassName('GeofenceRow')
class Geofences extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();

  /// `circle` or `polygon`.
  TextColumn get shape => text()();
  RealColumn get centerLatitude => real().nullable()();
  RealColumn get centerLongitude => real().nullable()();
  RealColumn get radiusMeters => real().nullable()();

  /// `[[lat, lng], ...]`. JSON instead of a child table: vertices are always
  /// read and written together with their zone.
  TextColumn get verticesJson => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Enter/exit log (F5). Deleted together with its zone.
@DataClassName('GeofenceEventRow')
@TableIndex(name: 'geofence_events_recorded_at', columns: {#recordedAt})
class GeofenceEvents extends Table {
  TextColumn get geofenceId => text()();
  TextColumn get vehicleId => text()();

  /// `enter` or `exit`.
  TextColumn get transition => text()();
  DateTimeColumn get recordedAt => dateTime()();
  RealColumn get latitude => real()();
  RealColumn get longitude => real()();

  /// A vehicle crosses a zone edge at most once per instant, so re-saving an
  /// event is a no-op (insert-or-ignore).
  @override
  Set<Column<Object>> get primaryKey => {geofenceId, vehicleId, recordedAt};
}

/// Driver mode's offline queue: samples recorded on this device that the
/// server has not accepted yet. Separate from [PositionSamples], which is a
/// disposable cache of other vehicles' history; this table must never be
/// trimmed by the retention policy.
@DataClassName('QueuedPositionRow')
class QueuedPositions extends Table {
  /// Insertion order, so the oldest samples are sent first.
  IntColumn get id => integer().autoIncrement()();
  TextColumn get vehicleId => text()();
  RealColumn get latitude => real()();
  RealColumn get longitude => real()();
  RealColumn get headingDeg => real()();
  RealColumn get speedKmh => real()();
  IntColumn get batteryPercent => integer().nullable()();
  DateTimeColumn get recordedAt => dateTime()();

  /// The same fix is never queued twice (insert-or-ignore).
  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {vehicleId, recordedAt},
  ];
}

/// Driver mode's destinations for the running shift: stops assigned by the
/// fleet (refreshed from the server) and the driver's own. Cleared when the
/// shift ends.
@DataClassName('ItineraryStopRow')
class ItineraryStops extends Table {
  /// `a:<server id>` (assigned) or `o:<local id>` (the driver's own).
  TextColumn get id => text()();
  TextColumn get name => text()();
  RealColumn get latitude => real()();
  RealColumn get longitude => real()();
  BoolColumn get isOwn => boolean()();

  /// Server order for assigned stops; creation order for own stops.
  IntColumn get sortOrder => integer()();
  DateTimeColumn get arrivedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// The app's single SQLite database (via Drift). See docs/DECISIONS.md
/// ADR-003 for why Drift over Hive/Isar/shared_preferences.
@DriftDatabase(
  tables: [
    PositionSamples,
    SettingEntries,
    Geofences,
    GeofenceEvents,
    QueuedPositions,
    ItineraryStops,
  ],
)
class AppDatabase extends _$AppDatabase {
  /// Pass an in-memory executor in tests.
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'fleet_tracker'));

  /// v1: position cache and settings (MVP).
  /// v2: geofences and geofence events (F5).
  /// v3: driver mode's offline upload queue.
  /// v4: driver mode's destinations.
  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.createTable(geofences);
        await m.createTable(geofenceEvents);
        await m.createIndex(geofenceEventsRecordedAt);
      }
      if (from < 3) {
        await m.createTable(queuedPositions);
      }
      if (from < 4) {
        await m.createTable(itineraryStops);
      }
    },
  );
}
