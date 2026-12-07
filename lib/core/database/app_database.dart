import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// The phone's one SQLite file. It holds everything the app keeps on the device:
///
///   settings     – theme and language (key / value)
///   session      – the signed-in user and token (at most one row)
///   rider_queue  – delivery actions waiting to sync, in the order the rider tapped them
///   route_cache  – the last route the rider downloaded, for when there is no signal
class AppDatabase {
  AppDatabase._(this.db);
  final Database db;

  static const int _version = 1;
  static const String fileName = 'dairy_delivery.db';

  /// Opens (and on first run creates) the database. Tests pass [factory] and an in-memory [path].
  static Future<AppDatabase> open({DatabaseFactory? factory, String? path}) async {
    final f = factory ?? databaseFactory;
    final dbPath = path ?? p.join(await f.getDatabasesPath(), fileName);
    final db = await f.openDatabase(
      dbPath,
      options: OpenDatabaseOptions(version: _version, onCreate: _create),
    );
    return AppDatabase._(db);
  }

  static Future<void> _create(Database db, int version) async {
    await db.execute('CREATE TABLE settings (key TEXT PRIMARY KEY, value TEXT NOT NULL)');
    await db.execute('''
      CREATE TABLE session (
        id INTEGER PRIMARY KEY CHECK (id = 1),
        token TEXT NOT NULL,
        user_id INTEGER NOT NULL,
        role TEXT NOT NULL,
        phone TEXT NOT NULL,
        name TEXT
      )''');
    await db.execute('''
      CREATE TABLE rider_queue (
        client_action_id TEXT PRIMARY KEY,
        rider_id INTEGER NOT NULL,
        position INTEGER NOT NULL,
        payload TEXT NOT NULL
      )''');
    await db.execute('CREATE INDEX idx_rider_queue_rider ON rider_queue (rider_id, position)');
    await db.execute('''
      CREATE TABLE route_cache (
        rider_id INTEGER PRIMARY KEY,
        payload TEXT NOT NULL,
        saved_at INTEGER NOT NULL
      )''');
  }

  Future<void> close() => db.close();
}
