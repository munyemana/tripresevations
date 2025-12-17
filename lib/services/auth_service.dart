import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'api_service.dart';

class AuthService {
  static const String _storageKey = 'user_token';
  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  final ApiService _apiService = ApiService();

  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiService.baseUrl}/api/login.php'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email,
          'password': password,
          'platform': 'mobile',
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        // Sauvegarder le token
        await _storage.write(key: _storageKey, value: data['token']);

        // Sauvegarder les informations utilisateur
        await _storage.write(
            key: 'user_data',
            value: jsonEncode(data['user'])
        );

        return {
          'success': true,
          'user': data['user'],
          'token': data['token'],
        };
      } else {
        final error = jsonDecode(response.body);
        return {
          'success': false,
          'message': error['message'] ?? 'Erreur de connexion',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Erreur réseau: $e',
      };
    }
  }

  Future<bool> isLoggedIn() async {
    final token = await _storage.read(key: _storageKey);
    if (token == null) return false;

    try {
      final response = await http.post(
        Uri.parse('${ApiService.baseUrl}/api/validate_token.php'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'token': token}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['valid']) {
          // Mettre à jour les données utilisateur
          await _storage.write(
              key: 'user_data',
              value: jsonEncode(data['user'])
          );
          return true;
        }
      }
    } catch (e) {
      print('Erreur validation token: $e');
    }

    // Token invalide, nettoyer le stockage
    await logout();
    return false;
  }

  Future<Map<String, dynamic>?> getUserData() async {
    final userData = await _storage.read(key: 'user_data');
    if (userData != null) {
      return jsonDecode(userData);
    }
    return null;
  }

  Future<String?> getToken() async {
    return await _storage.read(key: _storageKey);
  }

  Future<void> logout() async {
    final token = await getToken();

    if (token != null) {
      try {
        await http.post(
          Uri.parse('${ApiService.baseUrl}/api/logout.php'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'token': token}),
        );
      } catch (e) {
        print('Erreur logout: $e');
      }
    }

    // Nettoyer le stockage local
    await _storage.delete(key: _storageKey);
    await _storage.delete(key: 'user_data');
  }
}