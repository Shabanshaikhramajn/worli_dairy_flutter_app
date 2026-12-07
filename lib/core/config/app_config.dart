import 'dart:io' show Platform;

/// Where the backend lives. Override at run time:
///   flutter run --dart-define=API_BASE_URL=https://your-backend.example.com
class AppConfig {
  static const String _override = String.fromEnvironment('API_BASE_URL');

  static String get baseUrl {
    if (_override.isNotEmpty) return _override;
    // The Android emulator reaches the host machine at 10.0.2.2; the iOS simulator can use localhost.
    if (Platform.isAndroid) return 'http://10.0.2.2:4000';
    return 'http://localhost:4000';
  }
}
