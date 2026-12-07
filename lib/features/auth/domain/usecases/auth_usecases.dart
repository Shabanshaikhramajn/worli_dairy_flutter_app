import '../entities/session_user.dart';
import '../repositories/auth_repository.dart';

class RestoreSession {
  RestoreSession(this._repo);
  final AuthRepository _repo;
  Future<SessionUser?> call() => _repo.restore();
}

class RequestOtp {
  RequestOtp(this._repo);
  final AuthRepository _repo;
  Future<String?> call(String phone) => _repo.requestOtp(phone);
}

class SignIn {
  SignIn(this._repo);
  final AuthRepository _repo;
  Future<SessionUser> call(String phone, String otp) => _repo.login(phone, otp);
}

class SignOut {
  SignOut(this._repo);
  final AuthRepository _repo;
  Future<void> call() => _repo.logout();
}
