/// The one error type the rest of the app deals with. Data sources turn HTTP problems into this,
/// so the domain and presentation layers never need to know about HTTP.
class AppException implements Exception {
  AppException(this.status, this.code, this.message, [this.extra = const <String, dynamic>{}]);

  /// HTTP status, or 0 when the server could not be reached at all.
  final int status;
  final String code;

  /// English text from the server (or a built-in fallback). Screens show a translated message for [isNetwork].
  final String message;
  final Map<String, dynamic> extra;

  bool get isNetwork => status == 0 && code == 'NETWORK';

  @override
  String toString() => message;
}
