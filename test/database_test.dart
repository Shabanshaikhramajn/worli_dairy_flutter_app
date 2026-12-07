import 'package:dairy_delivery/core/database/app_database.dart';
import 'package:dairy_delivery/core/database/settings_local_data_source.dart';
import 'package:dairy_delivery/features/auth/data/datasources/auth_data_sources.dart';
import 'package:dairy_delivery/features/rider/data/datasources/rider_data_sources.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Map<String, dynamic> _action(String id) => {'client_action_id': id, 'delivery_id': 1, 'outcome': 'delivered'};

void main() {
  late AppDatabase db;

  setUpAll(sqfliteFfiInit);

  // A fresh in-memory database for every test.
  setUp(() async => db = await AppDatabase.open(factory: databaseFactoryFfi, path: inMemoryDatabasePath));
  tearDown(() => db.close());

  test('settings: a saved value is read back, and saving again replaces it', () async {
    final settings = SettingsLocalDataSource(db);
    expect(await settings.get('theme_mode'), isNull);
    await settings.put('theme_mode', 'dark');
    await settings.put('theme_mode', 'light');
    expect(await settings.get('theme_mode'), 'light');
  });

  test('session: save, read, and clear on sign-out', () async {
    final auth = AuthLocalDataSource(db);
    expect(await auth.read(), isNull);
    await auth.save((token: 't1', userId: 7, role: 'rider', phone: '9100000001', name: 'Ravi'));
    await auth.save((token: 't2', userId: 8, role: 'customer', phone: '9000000001', name: null)); // only one session at a time
    final saved = await auth.read();
    expect(saved!.token, 't2');
    expect(saved.userId, 8);
    expect(saved.name, isNull);
    await auth.clear();
    expect(await auth.read(), isNull);
  });

  test('rider queue: keeps the tap order and is kept apart per rider', () async {
    final one = RiderLocalDataSource(db, 1);
    final two = RiderLocalDataSource(db, 2);
    await one.saveQueue([_action('c'), _action('a'), _action('b')]);
    await two.saveQueue([_action('x')]);

    expect((await one.loadQueue()).map((a) => a['client_action_id']), ['c', 'a', 'b']);
    expect((await two.loadQueue()).map((a) => a['client_action_id']), ['x']);

    await one.saveQueue([_action('b')]); // replaces rider 1's queue only
    expect((await one.loadQueue()).map((a) => a['client_action_id']), ['b']);
    expect((await two.loadQueue()).length, 1);
  });

  test('rider queue: a damaged row is skipped, the rest still load', () async {
    final rider = RiderLocalDataSource(db, 1);
    await rider.saveQueue([_action('a'), _action('b')]);
    await db.db.update('rider_queue', {'payload': '{not json'}, where: 'client_action_id = ?', whereArgs: ['a']);
    expect((await rider.loadQueue()).map((a) => a['client_action_id']), ['b']);
  });

  test('route cache: the last route is stored and replaced per rider', () async {
    final rider = RiderLocalDataSource(db, 1);
    expect(await rider.loadRoute(), isNull);
    await rider.saveRoute({'date': '2026-12-08'});
    await rider.saveRoute({'date': '2026-12-09'});
    expect((await rider.loadRoute())!['date'], '2026-12-09');
    expect(await RiderLocalDataSource(db, 2).loadRoute(), isNull);
  });
}
