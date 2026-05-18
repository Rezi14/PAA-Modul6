import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  static const String baseUrl = 'https://car-rental-api-silk.vercel.app';
  
  String? _accessToken;
  String? _refreshToken;

  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  String? get accessToken => _accessToken;

  // Initialize and load tokens from local storage
  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _accessToken = prefs.getString('access_token');
    _refreshToken = prefs.getString('refresh_token');
  }

  // Save tokens both in memory and local storage
  Future<void> saveTokens(String access, String refresh) async {
    _accessToken = access;
    _refreshToken = refresh;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('access_token', access);
    await prefs.setString('refresh_token', refresh);
  }

  // Clear tokens when logging out
  Future<void> clearTokens() async {
    _accessToken = null;
    _refreshToken = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('access_token');
    await prefs.remove('refresh_token');
  }

  // Generate headers with JWT token
  Map<String, String> _getHeaders() {
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (_accessToken != null && _accessToken!.isNotEmpty) {
      headers['Authorization'] = 'Bearer $_accessToken';
    }
    return headers;
  }

  // Perform a GET Request
  Future<dynamic> get(String endpoint) async {
    final url = Uri.parse('$baseUrl$endpoint');
    try {
      final response = await http.get(url, headers: _getHeaders());
      return _processResponse(response, () => get(endpoint));
    } catch (e) {
      throw Exception('Gagal menghubungi server: $e');
    }
  }

  // Perform a POST Request
  Future<dynamic> post(String endpoint, Map<String, dynamic> body) async {
    final url = Uri.parse('$baseUrl$endpoint');
    try {
      final response = await http.post(
        url,
        headers: _getHeaders(),
        body: jsonEncode(body),
      );
      return _processResponse(response, () => post(endpoint, body));
    } catch (e) {
      throw Exception('Gagal menghubungi server: $e');
    }
  }

  // Perform a PUT Request
  Future<dynamic> put(String endpoint, Map<String, dynamic> body) async {
    final url = Uri.parse('$baseUrl$endpoint');
    try {
      final response = await http.put(
        url,
        headers: _getHeaders(),
        body: jsonEncode(body),
      );
      return _processResponse(response, () => put(endpoint, body));
    } catch (e) {
      throw Exception('Gagal menghubungi server: $e');
    }
  }

  // Perform a DELETE Request
  Future<dynamic> delete(String endpoint) async {
    final url = Uri.parse('$baseUrl$endpoint');
    try {
      final response = await http.delete(url, headers: _getHeaders());
      return _processResponse(response, () => delete(endpoint));
    } catch (e) {
      throw Exception('Gagal menghubungi server: $e');
    }
  }

  // Process the HTTP response and handle token refresh on 401
  Future<dynamic> _processResponse(http.Response response, Future<dynamic> Function() retryCallback) async {
    final int statusCode = response.statusCode;
    
    // Attempt parsing JSON
    Map<String, dynamic> bodyMap = {};
    try {
      if (response.body.isNotEmpty) {
        bodyMap = jsonDecode(response.body);
      }
    } catch (_) {}

    if (statusCode >= 200 && statusCode < 300) {
      return bodyMap;
    }

    // Handle 401 Unauthorized - Attempt refresh token
    if (statusCode == 401 && _refreshToken != null && _refreshToken!.isNotEmpty) {
      final success = await _attemptTokenRefresh();
      if (success) {
        // Retry the original request with new token
        return await retryCallback();
      }
    }

    // Extract error message
    final String errorMsg = bodyMap['message'] ?? 'Terjadi kesalahan sistem (${response.statusCode})';
    throw ApiException(
      message: errorMsg,
      statusCode: statusCode,
      errors: bodyMap['errors'],
    );
  }

  // Call the refresh token API endpoint
  Future<bool> _attemptTokenRefresh() async {
    final url = Uri.parse('$baseUrl/api/auth/refresh');
    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({'refreshToken': _refreshToken}),
      );

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);
        if (body['success'] == true && body['data'] != null) {
          final data = body['data'];
          final String newAccess = data['accessToken'] ?? '';
          final String newRefresh = data['refreshToken'] ?? _refreshToken ?? '';
          if (newAccess.isNotEmpty) {
            await saveTokens(newAccess, newRefresh);
            return true;
          }
        }
      }
    } catch (_) {}
    
    // Clear tokens if refresh fails to trigger login redirect
    await clearTokens();
    return false;
  }
}

class ApiException implements Exception {
  final String message;
  final int statusCode;
  final dynamic errors;

  ApiException({
    required this.message,
    required this.statusCode,
    this.errors,
  });

  @override
  String toString() => message;
}
