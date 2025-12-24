import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthStorage {
  static const _storage = FlutterSecureStorage();

  static const _tokenKey = 'jwt_token';
  static const _userIdKey = 'user_id';
  static const _fullNameKey = 'full_name';
  static const _roleKey = 'role';
  static const _emailKey = 'email';

  static Future<void> saveSession({
    required String token,
    required int userId,
    required String fullName,
    required String role,
    required String email,
  }) async {
    await _storage.write(key: _tokenKey, value: token);
    await _storage.write(key: _userIdKey, value: userId.toString());
    await _storage.write(key: _fullNameKey, value: fullName);
    await _storage.write(key: _roleKey, value: role);
    await _storage.write(key: _emailKey, value: email);
  }

  static Future<String?> getToken() async {
    return _storage.read(key: _tokenKey);
  }

  static Future<int?> getUserId() async {
    final v = await _storage.read(key: _userIdKey);
    if (v == null) return null;
    return int.tryParse(v);
  }

  static Future<String?> getFullName() async {
    return _storage.read(key: _fullNameKey);
  }

  static Future<String?> getRole() async {
    return _storage.read(key: _roleKey);
  }

  static Future<String?> getEmail() async {
    return _storage.read(key: _emailKey);
  }

  static Future<void> clearToken() async {
    await _storage.delete(key: _tokenKey);
    await _storage.delete(key: _userIdKey);
    await _storage.delete(key: _fullNameKey);
    await _storage.delete(key: _roleKey);
    await _storage.delete(key: _emailKey);
  }
}
