import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final ApiService api;
  late final AuthService _authService;

  User? user;
  bool isLoading = false;
  String? error;

  AuthProvider(this.api) {
    _authService = AuthService(api);
  }

  bool get isAuthenticated => api.token != null && user != null;

  Future<void> restoreSession() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    if (token == null) return;

    api.token = token;
    try {
      user = await _authService.me();
    } catch (_) {
      await prefs.remove('token');
      api.token = null;
    }
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    return _runAuth(() => _authService.login(email, password));
  }

  Future<bool> register(String email, String password, String fullName, String role) async {
    return _runAuth(() => _authService.register(email: email, password: password, fullName: fullName, role: role));
  }

  Future<bool> _runAuth(Future<AuthResult> Function() action) async {
    isLoading = true;
    error = null;
    notifyListeners();
    try {
      final result = await action();
      user = result.user;
      api.token = result.token;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('token', result.token);
      isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      error = e.toString();
      isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    api.token = null;
    user = null;
    notifyListeners();
  }
}
