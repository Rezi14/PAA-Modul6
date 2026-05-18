import '../models/user_model.dart';
import 'api_service.dart';

class AuthService {
  final ApiService _apiService = ApiService();

  // Login
  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final response = await _apiService.post('/api/auth/login', {
      'email': email,
      'password': password,
    });

    if (response['success'] == true && response['data'] != null) {
      final data = response['data'];
      final String accessToken = data['accessToken'] ?? '';
      final String refreshToken = data['refreshToken'] ?? '';
      final userJson = data['user'] ?? {};

      await _apiService.saveTokens(accessToken, refreshToken);
      return {
        'user': UserModel.fromJson(userJson),
      };
    } else {
      throw Exception(response['message'] ?? 'Login gagal.');
    }
  }

  // Register
  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
    required String phone,
  }) async {
    final response = await _apiService.post('/api/auth/register', {
      'name': name,
      'email': email,
      'password': password,
      'phone': phone,
    });

    if (response['success'] == true && response['data'] != null) {
      final data = response['data'];
      final String accessToken = data['accessToken'] ?? '';
      final String refreshToken = data['refreshToken'] ?? '';
      final userJson = data['user'] ?? {};

      await _apiService.saveTokens(accessToken, refreshToken);
      return {
        'user': UserModel.fromJson(userJson),
      };
    } else {
      throw Exception(response['message'] ?? 'Pendaftaran gagal.');
    }
  }

  // Get Profile
  Future<UserModel> getProfile() async {
    final response = await _apiService.get('/api/auth/me');
    if (response['success'] == true && response['data'] != null) {
      final userJson = response['data']['user'] ?? {};
      return UserModel.fromJson(userJson);
    } else {
      throw Exception(response['message'] ?? 'Gagal mengambil profil.');
    }
  }

  // Update Profile
  Future<UserModel> updateProfile({
    required String name,
    required String phone,
    String? avatar,
    Map<String, dynamic>? address,
    Map<String, dynamic>? drivingLicense,
  }) async {
    final response = await _apiService.put('/api/users/profile', {
      'name': name,
      'phone': phone,
      'avatar': ?avatar,
      'address': ?address,
      'drivingLicense': ?drivingLicense,
    });

    if (response['success'] == true) {
      if (response['data'] != null && response['data']['user'] != null) {
        return UserModel.fromJson(response['data']['user']);
      }
      // If updated user object is not returned in update response, fall back to fetching current profile details
      return await getProfile();
    } else {
      throw Exception(response['message'] ?? 'Gagal memperbarui profil.');
    }
  }

  // Logout
  Future<void> logout() async {
    try {
      await _apiService.post('/api/auth/logout', {});
    } catch (_) {}
    await _apiService.clearTokens();
  }
}
