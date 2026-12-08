/// Where the backend lives. Override at run time:
///   flutter run --dart-define=API_BASE_URL=http://10.0.2.2:4000      (a backend running on your own computer)
/// With no override the app uses the deployed backend on Render.
class AppConfig {
  static const String deployedUrl = 'https://dairy-delivery-api.onrender.com';
  static const String _override = String.fromEnvironment('API_BASE_URL', defaultValue: deployedUrl);

  static String get baseUrl => _override;
}
