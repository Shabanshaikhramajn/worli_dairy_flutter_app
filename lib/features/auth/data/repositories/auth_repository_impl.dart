import '../../../../core/error/app_exception.dart';
import '../../../../core/network/api_client.dart';
import '../../domain/entities/session_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_data_sources.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._api, this._remote, this._local);

  final ApiClient _api;
  final AuthRemoteDataSource _remote;
  final AuthLocalDataSource _local;

  @override
  Future<SessionUser?> restore() async {
    final saved = await _local.read();
    if (saved == null) return null;
    _api.token = saved.token;
    return SessionUser(id: saved.userId, role: saved.role, phone: saved.phone, name: saved.name);
  }

  @override
  Future<String?> requestOtp(String phone) async => (await _remote.requestOtp(phone))['hint'] as String?;

  @override
  Future<SessionUser> login(String phone, String otp) async {
    final res = await _remote.login(phone, otp);
    final u = res['user'] as Map<String, dynamic>;
    if (u['role'] == 'admin') throw AppException(403, 'ADMIN_USES_WEB', 'Admins use the web admin panel, not this app.');
    final user = SessionUser(id: (u['id'] as num).toInt(), role: u['role'] as String, phone: u['phone'] as String, name: u['name'] as String?);
    _api.token = res['token'] as String;
    await _local.save((token: _api.token!, userId: user.id, role: user.role, phone: user.phone, name: user.name));
    return user;
  }

  @override
  Future<void> logout() async {
    _api.token = null;
    await _local.clear();
  }
}
