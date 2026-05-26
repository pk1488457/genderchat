import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/user.dart';
import '../services/api_service.dart';

class AuthProvider with ChangeNotifier {
  User? _user;
  String? _token;
  final ApiService _api = ApiService(); // Single instance
  bool _isLoading = false;
  String? _error;

  User? get user => _user;
  String? get token => _token;
  bool get isAuthenticated => _user != null && _token != null;
  bool get isLoading => _isLoading;
  String? get error => _error;
  ApiService get api => _api; // Expose API service

  AuthProvider() {
    _loadFromStorage();
  }

  Future<void> _loadFromStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userJson = prefs.getString('user');
      final token = prefs.getString('token');

      print('🔍 Loading from storage...');
      print('User data: ${userJson != null ? "Found" : "Not found"}');
      print('Token: ${token != null ? "Found" : "Not found"}');

      if (userJson != null && token != null) {
        _user = User.fromJson(json.decode(userJson));
        _token = token;
        _api.setToken(token); // ⭐ IMPORTANT: Set token in API service
        print('✅ Loaded user: ${_user?.name}');
        notifyListeners();
      }
    } catch (e) {
      print('❌ Error loading from storage: $e');
    }
  }

  Future<void> _saveToStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (_user != null && _token != null) {
        await prefs.setString('user', json.encode(_user!.toJson()));
        await prefs.setString('token', _token!);
        print('✅ Saved to storage');
      }
    } catch (e) {
      print('❌ Error saving to storage: $e');
    }
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
    required String gender,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      print('📝 Attempting registration...');
      final response = await _api.register(
        name: name,
        email: email,
        password: password,
        gender: gender,
      );

      _user = User.fromJson(response['user']);
      _token = response['token'];
      _api.setToken(_token); // ⭐ IMPORTANT: Set token immediately

      await _saveToStorage();

      print('✅ Registration successful');
      print('User: ${_user?.name}');
      print('Token: ${_token?.substring(0, 20)}...');

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      print('❌ Registration failed: $e');
      _error = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      print('🔐 Attempting login...');
      final response = await _api.login(email: email, password: password);

      _user = User.fromJson(response['user']);
      _token = response['token'];
      _api.setToken(_token); // ⭐ IMPORTANT: Set token immediately

      await _saveToStorage();

      print('✅ Login successful');
      print('User: ${_user?.name}');
      print('Token: ${_token?.substring(0, 20)}...');

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      print('❌ Login failed: $e');
      _error = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    print('👋 Logging out...');
    _user = null;
    _token = null;
    _api.setToken(null);
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}