import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TokenStorage {
  static final TokenStorage _instance = TokenStorage._internal();
  factory TokenStorage() => _instance;
  TokenStorage._internal();

  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  static const String _keyToken = 'sanctum_bearer_token';
  static const String _keyUser = 'sanctum_user_profile';
  static const String _keyRole = 'sanctum_user_role';

  String? _inMemoryToken;
  Map<String, dynamic>? _inMemoryUser;
  String? _inMemoryRole;

  /// Simpan Bearer Token Sanctum secara aman HANYA di FlutterSecureStorage
  Future<void> saveToken(String token) async {
    _inMemoryToken = token;
    try {
      await _secureStorage.write(key: _keyToken, value: token);
    } catch (_) {}
  }

  /// Ambil Bearer Token HANYA dari memory atau FlutterSecureStorage
  Future<String?> getToken() async {
    if (_inMemoryToken != null && _inMemoryToken!.isNotEmpty) {
      return _inMemoryToken;
    }
    try {
      final token = await _secureStorage.read(key: _keyToken);
      if (token != null && token.isNotEmpty) {
        _inMemoryToken = token;
        return token;
      }
    } catch (_) {}
    return null;
  }

  /// Periksa apakah token ada
  Future<bool> hasToken() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  /// Simpan data profil user (JSON)
  Future<void> saveUser(Map<String, dynamic> userMap) async {
    _inMemoryUser = userMap;
    if (userMap.containsKey('role')) {
      _inMemoryRole = userMap['role']?.toString();
    }
    final userJson = jsonEncode(userMap);
    try {
      await _secureStorage.write(key: _keyUser, value: userJson);
      if (userMap.containsKey('role')) {
        await _secureStorage.write(key: _keyRole, value: userMap['role'].toString());
      }
    } catch (_) {
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_keyUser, userJson);
        if (userMap.containsKey('role')) {
          await prefs.setString(_keyRole, userMap['role'].toString());
        }
      } catch (_) {}
    }
  }

  /// Ambil data profil user yang tersimpan
  Future<Map<String, dynamic>?> getUser() async {
    if (_inMemoryUser != null) {
      return _inMemoryUser;
    }
    String? userJson;
    try {
      userJson = await _secureStorage.read(key: _keyUser);
    } catch (_) {
      try {
        final prefs = await SharedPreferences.getInstance();
        userJson = prefs.getString(_keyUser);
      } catch (_) {}
    }

    if (userJson != null && userJson.isNotEmpty) {
      try {
        _inMemoryUser = jsonDecode(userJson) as Map<String, dynamic>;
        return _inMemoryUser;
      } catch (_) {}
    }
    return null;
  }

  /// Ambil role akun tersimpan ('admin', 'staff', 'customer')
  Future<String?> getRole() async {
    if (_inMemoryRole != null && _inMemoryRole!.isNotEmpty) {
      return _inMemoryRole;
    }
    try {
      final role = await _secureStorage.read(key: _keyRole);
      if (role != null && role.isNotEmpty) {
        _inMemoryRole = role;
        return role;
      }
    } catch (_) {
      try {
        final prefs = await SharedPreferences.getInstance();
        final role = prefs.getString(_keyRole);
        if (role != null && role.isNotEmpty) {
          _inMemoryRole = role;
          return role;
        }
      } catch (_) {}
    }
    return null;
  }

  /// Hapus token dan data sesi saat logout
  Future<void> clearAuth() async {
    _inMemoryToken = null;
    _inMemoryUser = null;
    _inMemoryRole = null;
    try {
      await _secureStorage.delete(key: _keyToken);
      await _secureStorage.delete(key: _keyUser);
      await _secureStorage.delete(key: _keyRole);
    } catch (_) {}

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_keyToken);
      await prefs.remove(_keyUser);
      await prefs.remove(_keyRole);
    } catch (_) {}
  }
}
