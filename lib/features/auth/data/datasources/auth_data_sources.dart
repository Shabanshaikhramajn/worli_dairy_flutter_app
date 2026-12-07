import 'package:sqflite/sqflite.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/network/api_client.dart';

class AuthRemoteDataSource {
  AuthRemoteDataSource(this._api);
  final ApiClient _api;

  Future<Map<String, dynamic>> requestOtp(String phone) async => await _api.post('/auth/request-otp', body: {'phone': phone}) as Map<String, dynamic>;

  Future<Map<String, dynamic>> login(String phone, String otp) async => await _api.post('/auth/login', body: {'phone': phone, 'otp': otp}) as Map<String, dynamic>;
}

typedef SavedSession = ({String token, int userId, String role, String phone, String? name});

/// The signed-in user is remembered in the `session` table so the app opens straight to the right screen.
class AuthLocalDataSource {
  AuthLocalDataSource(this._database);
  final AppDatabase _database;

  Future<SavedSession?> read() async {
    final rows = await _database.db.query('session', limit: 1);
    if (rows.isEmpty) return null;
    final r = rows.first;
    return (token: r['token'] as String, userId: r['user_id'] as int, role: r['role'] as String, phone: r['phone'] as String, name: r['name'] as String?);
  }

  Future<void> save(SavedSession s) => _database.db.insert(
        'session',
        {'id': 1, 'token': s.token, 'user_id': s.userId, 'role': s.role, 'phone': s.phone, 'name': s.name},
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

  Future<void> clear() => _database.db.delete('session');
}
