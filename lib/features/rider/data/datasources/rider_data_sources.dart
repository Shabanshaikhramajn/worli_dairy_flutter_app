import 'dart:convert';

import 'package:sqflite/sqflite.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/network/api_client.dart';

class RiderRemoteDataSource {
  RiderRemoteDataSource(this._api);
  final ApiClient _api;

  Future<Map<String, dynamic>> route() async => await _api.get('/rider/route') as Map<String, dynamic>;
  Future<Map<String, dynamic>> reorder(String date, List<int> ids) async => await _api.post('/rider/route/order', body: {'date': date, 'delivery_ids': ids}) as Map<String, dynamic>;
  Future<Map<String, dynamic>> sync(List<Map<String, dynamic>> actions) async => await _api.post('/rider/sync', body: {'actions': actions}) as Map<String, dynamic>;
  Future<Map<String, dynamic>> leaderboard() async => await _api.get('/rider/leaderboard') as Map<String, dynamic>;
}

/// The offline queue and the last route live in SQLite on the phone, per rider.
class RiderLocalDataSource {
  RiderLocalDataSource(this._database, this.riderId);
  final AppDatabase _database;
  final int riderId;

  /// Queue rows come back in the order the rider tapped them (`position`).
  Future<List<Map<String, dynamic>>> loadQueue() async {
    final rows = await _database.db.query('rider_queue', where: 'rider_id = ?', whereArgs: [riderId], orderBy: 'position ASC');
    final out = <Map<String, dynamic>>[];
    for (final r in rows) {
      try {
        out.add((jsonDecode(r['payload'] as String) as Map).cast<String, dynamic>());
      } catch (_) {
        // A damaged row is skipped rather than blocking every other delivery behind it.
      }
    }
    return out;
  }

  /// Replaces this rider's queue in one transaction, so a crash can never leave half of it written.
  Future<void> saveQueue(List<Map<String, dynamic>> queue) => _database.db.transaction((txn) async {
        await txn.delete('rider_queue', where: 'rider_id = ?', whereArgs: [riderId]);
        for (var i = 0; i < queue.length; i++) {
          await txn.insert('rider_queue', {
            'client_action_id': queue[i]['client_action_id'] as String,
            'rider_id': riderId,
            'position': i,
            'payload': jsonEncode(queue[i]),
          });
        }
      });

  Future<void> saveRoute(Map<String, dynamic> route) => _database.db.insert(
        'route_cache',
        {'rider_id': riderId, 'payload': jsonEncode(route), 'saved_at': DateTime.now().millisecondsSinceEpoch},
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

  Future<Map<String, dynamic>?> loadRoute() async {
    final rows = await _database.db.query('route_cache', columns: ['payload'], where: 'rider_id = ?', whereArgs: [riderId], limit: 1);
    if (rows.isEmpty) return null;
    try {
      return (jsonDecode(rows.first['payload'] as String) as Map).cast<String, dynamic>();
    } catch (_) {
      return null;
    }
  }
}
