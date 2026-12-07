import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../error/app_exception.dart';

/// Small JSON-over-HTTP client. It knows nothing about screens; it only turns responses into data
/// or an [AppException].
class ApiClient {
  ApiClient({required this.baseUrl, http.Client? client}) : _client = client ?? http.Client();

  final String baseUrl;
  final http.Client _client;
  String? token;

  /// Called when the server says the token is no longer valid (so the app can sign the user out).
  void Function()? onUnauthorized;

  Future<dynamic> get(String path, {Map<String, String>? query}) => _send('GET', path, query: query);
  Future<dynamic> post(String path, {Object? body}) => _send('POST', path, body: body ?? <String, dynamic>{});
  Future<dynamic> put(String path, {Object? body}) => _send('PUT', path, body: body ?? <String, dynamic>{});
  Future<dynamic> patch(String path, {Object? body}) => _send('PATCH', path, body: body ?? <String, dynamic>{});
  Future<dynamic> delete(String path) => _send('DELETE', path);

  Future<dynamic> _send(String method, String path, {Object? body, Map<String, String>? query, Duration timeout = const Duration(seconds: 15)}) async {
    final uri = Uri.parse('$baseUrl/api$path').replace(queryParameters: query);
    final request = http.Request(method, uri)
      ..headers['Content-Type'] = 'application/json'
      ..headers['Accept'] = 'application/json';
    final currentToken = token;
    if (currentToken != null) request.headers['Authorization'] = 'Bearer $currentToken';
    if (body != null) request.body = jsonEncode(body);

    http.Response response;
    try {
      final streamed = await _client.send(request).timeout(timeout);
      response = await http.Response.fromStream(streamed);
    } catch (_) {
      // SocketException, TimeoutException, HandshakeException … all mean "could not reach the server".
      throw AppException(0, 'NETWORK', 'No internet connection. Check your network and try again.');
    }

    dynamic data;
    if (response.body.isNotEmpty) {
      try {
        data = jsonDecode(utf8.decode(response.bodyBytes));
      } catch (_) {
        data = null;
      }
    }
    if (response.statusCode >= 200 && response.statusCode < 300) return data;

    if (response.statusCode == 401) onUnauthorized?.call();
    final error = (data is Map<String, dynamic> ? data['error'] : null) as Map<String, dynamic>?;
    throw AppException(
      response.statusCode,
      (error?['code'] as String?) ?? 'ERROR',
      (error?['message'] as String?) ?? 'Something went wrong (${response.statusCode}).',
      error ?? const <String, dynamic>{},
    );
  }
}
