import '../entities/session_user.dart';

abstract class AuthRepository {
  /// The user saved on this phone from last time, or null.
  Future<SessionUser?> restore();

  /// Asks the server to send an OTP. Returns a hint to show (the mock OTP, in this project).
  Future<String?> requestOtp(String phone);

  Future<SessionUser> login(String phone, String otp);

  Future<void> logout();
}
