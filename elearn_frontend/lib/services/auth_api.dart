import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/auth_response.dart';
import 'auth_storage.dart';

class AuthApi {
  static const String _baseUrl = 'http://localhost:8080/api';

  // LOGIN
  static Future<AuthResponse> login(String email, String password) async {
    final uri = Uri.parse('$_baseUrl/auth/login');
    final response = await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': email,
        'password': password,
      }),
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> data =
      jsonDecode(response.body) as Map<String, dynamic>;
      final auth = AuthResponse.fromJson(data);
      await AuthStorage.saveSession(
        token: auth.token,
        userId: auth.userId,
        fullName: auth.fullName,
        role: auth.role,
        email: email,
      );
      return auth;
    } else {
      throw Exception('Erreur de login: ${response.statusCode}');
    }
  }

  // REGISTER
  static Future<AuthResponse> register(
      String fullName, String email, String password) async {
    final uri = Uri.parse('$_baseUrl/auth/register');
    final response = await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'fullName': fullName,
        'email': email,
        'password': password,
      }),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      final Map<String, dynamic> data =
      jsonDecode(response.body) as Map<String, dynamic>;
      final auth = AuthResponse.fromJson(data);
      await AuthStorage.saveSession(
        token: auth.token,
        userId: auth.userId,
        fullName: auth.fullName,
        role: auth.role,
        email: email,
      );
      return auth;
    } else {
      throw Exception('Erreur d’inscription: ${response.statusCode}');
    }
  }
}
