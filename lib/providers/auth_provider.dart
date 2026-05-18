import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/api_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  
  UserModel? _currentUser;
  bool _isLoading = false;
  bool _isAutoLoading = true;
  String? _errorMessage;
  bool _isAuthenticated = false;

  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  bool get isAutoLoading => _isAutoLoading;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _isAuthenticated;

  // Attempt to auto login using stored token
  Future<void> tryAutoLogin() async {
    _isAutoLoading = true;
    notifyListeners();

    try {
      await ApiService().init();
      if (ApiService().accessToken != null && ApiService().accessToken!.isNotEmpty) {
        // Token exists, fetch profile details
        _currentUser = await _authService.getProfile();
        _isAuthenticated = true;
      }
    } catch (_) {
      // Auto login failed, clear token to start clean
      await _authService.logout();
      _currentUser = null;
      _isAuthenticated = false;
    } finally {
      _isAutoLoading = false;
      notifyListeners();
    }
  }

  // Login action
  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _authService.login(email: email, password: password);
      _currentUser = result['user'];
      _isAuthenticated = true;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Register action
  Future<bool> register(String name, String email, String password, String phone) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _authService.register(
        name: name,
        email: email,
        password: password,
        phone: phone,
      );
      _currentUser = result['user'];
      _isAuthenticated = true;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Update profile
  Future<bool> updateProfile({
    required String name,
    required String phone,
    String? avatar,
    Map<String, dynamic>? address,
    Map<String, dynamic>? drivingLicense,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _currentUser = await _authService.updateProfile(
        name: name,
        phone: phone,
        avatar: avatar,
        address: address,
        drivingLicense: drivingLicense,
      );
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Logout action
  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();
    
    await _authService.logout();
    _currentUser = null;
    _isAuthenticated = false;
    _isLoading = false;
    
    notifyListeners();
  }

  void clearErrorMessage() {
    _errorMessage = null;
    notifyListeners();
  }
}
