import 'package:sqflite/sqflite.dart';

import 'app_database.dart';

/// Small key / value settings (theme, language) stored in the `settings` table.
class SettingsLocalDataSource {
  SettingsLocalDataSource(this._database);
  final AppDatabase _database;

  Future<String?> get(String key) async {
    final rows = await _database.db.query('settings', columns: ['value'], where: 'key = ?', whereArgs: [key], limit: 1);
    return rows.isEmpty ? null : rows.first['value'] as String;
  }

  Future<void> put(String key, String value) => _database.db.insert('settings', {'key': key, 'value': value}, conflictAlgorithm: ConflictAlgorithm.replace);
}
