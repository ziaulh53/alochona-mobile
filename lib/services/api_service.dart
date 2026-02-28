import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/app_config.dart';
import 'storage_service.dart';

class ApiException implements Exception {
  final String message;
  final int statusCode;

  ApiException(this.message, this.statusCode);

  @override
  String toString() => message;
}

class ApiService {
  static final ApiService _instance = ApiService._();
  factory ApiService() => _instance;
  ApiService._();

  final _storage = StorageService();
  final _client = http.Client();

  // Callback set by AuthProvider to force logout on refresh failure
  void Function()? onForceLogout;

  Future<Map<String, String>> _headers() async {
    final token = await _storage.getAccessToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  Future<Map<String, dynamic>> _handleResponse(http.Response response) async {
    final body = jsonDecode(response.body) as Map<String, dynamic>;

    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (body['success'] == true) {
        return body;
      }
      throw ApiException(body['error'] ?? 'Unknown error', response.statusCode);
    }

    throw ApiException(
      body['error'] ?? 'Request failed',
      response.statusCode,
    );
  }

  Future<Map<String, dynamic>> _requestWithRetry(
    Future<http.Response> Function(Map<String, String> headers) request,
  ) async {
    var headers = await _headers();

    try {
      final response = await request(headers);

      if (response.statusCode == 401) {
        // Try refreshing the token
        final refreshed = await _refreshToken();
        if (refreshed) {
          headers = await _headers();
          final retryResponse = await request(headers);
          return _handleResponse(retryResponse);
        } else {
          onForceLogout?.call();
          throw ApiException('Session expired', 401);
        }
      }

      return _handleResponse(response);
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Network error: $e', 0);
    }
  }

  Future<bool> _refreshToken() async {
    try {
      final refreshToken = await _storage.getRefreshToken();
      if (refreshToken == null) return false;

      final response = await _client.post(
        Uri.parse('${AppConfig.apiUrl}/auth/refresh'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'refreshToken': refreshToken}),
      );

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        if (body['success'] == true && body['accessToken'] != null) {
          await _storage.saveAccessToken(body['accessToken']);
          return true;
        }
      }
      return false;
    } catch (_) {
      return false;
    }
  }

  Future<Map<String, dynamic>> get(String path) async {
    return _requestWithRetry(
      (headers) => _client.get(
        Uri.parse('${AppConfig.apiUrl}$path'),
        headers: headers,
      ),
    );
  }

  Future<Map<String, dynamic>> post(
    String path, {
    Map<String, dynamic>? body,
  }) async {
    return _requestWithRetry(
      (headers) => _client.post(
        Uri.parse('${AppConfig.apiUrl}$path'),
        headers: headers,
        body: body != null ? jsonEncode(body) : null,
      ),
    );
  }

  Future<Map<String, dynamic>> patch(
    String path, {
    Map<String, dynamic>? body,
  }) async {
    return _requestWithRetry(
      (headers) => _client.patch(
        Uri.parse('${AppConfig.apiUrl}$path'),
        headers: headers,
        body: body != null ? jsonEncode(body) : null,
      ),
    );
  }

  Future<Map<String, dynamic>> delete(String path) async {
    return _requestWithRetry(
      (headers) => _client.delete(
        Uri.parse('${AppConfig.apiUrl}$path'),
        headers: headers,
      ),
    );
  }
}
