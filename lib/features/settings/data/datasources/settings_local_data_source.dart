import '../../../../core/database/app_database.dart';
import '../../../../core/error/exceptions.dart';

/// Key/value access to the `setting_entries` table.
class SettingsLocalDataSource {
  const SettingsLocalDataSource(this._db);
  final AppDatabase _db;

  Future<Map<String, String>> readAll() async {
    try {
      final rows = await _db.select(_db.settingEntries).get();
      return {for (final r in rows) r.key: r.value};
    } catch (e) {
      throw CacheException(e);
    }
  }

  Future<void> writeAll(Map<String, String> values) async {
    try {
      await _db.batch((b) {
        b.insertAllOnConflictUpdate(_db.settingEntries, [
          for (final e in values.entries)
            SettingEntriesCompanion.insert(key: e.key, value: e.value),
        ]);
      });
    } catch (e) {
      throw CacheException(e);
    }
  }
}
