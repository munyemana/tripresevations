import 'package:flutter/material.dart';
import '../models/user.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();

  Map<String, dynamic>? _user;
  String? _token;
  bool _isLoading = false;
  bool _isAuthenticated = false;

  Map<String, dynamic>? get user => _user;
  String? get token => _token;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _isAuthenticated;

  AuthProvider() {
    _checkAuthentication();
  }

  Future<void> _checkAuthentication() async {
    _isLoading = true;
    notifyListeners();

    final isLoggedIn = await _authService.isLoggedIn();
    if (isLoggedIn) {
      _user = await _authService.getUserData();
      _token = await _authService.getToken();
      _isAuthenticated = true;
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<Map<String, dynamic>> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();

    final result = await _authService.login(email, password);

    if (result['success']) {
      _user = result['user'];
      _token = result['token'];
      //print(token);
      _isAuthenticated = true;
    }

    _isLoading = false;
    notifyListeners();
print(result);
    return result;
  }

  Future<void> logout() async {
    await _authService.logout();

    _user = null;
    _token = null;
    _isAuthenticated = false;

    notifyListeners();
  }

  Future<void> updateUserData(Map<String, dynamic> newData) async {
    _user = {...?_user, ...newData};
    notifyListeners();
  }

  bool isAdmin() {
    return _user?['role'] == 'admin';
  }

  bool isClient() {
    return _user?['role'] == 'client';
  }
}