import '../../core/network/api_client.dart';
import '../../core/network/api_config.dart';

class AuthApiService {
  static final AuthApiService _instance = AuthApiService._internal();
  factory AuthApiService() => _instance;
  AuthApiService._internal();

  final ApiClient _client = ApiClient();

  /// Login Pengguna via Laravel Sanctum (POST /api/v1/auth/login)
  Future<Map<String, dynamic>> login({
    required String identifier,
    required String password,
    String deviceName = 'smart-water-flutter',
  }) async {
    final response = await _client.post(
      ApiConfig.login,
      body: {
        'identifier': identifier.trim(),
        'password': password,
        'device_name': deviceName,
      },
      requiresAuth: false,
    );

    if (response is Map<String, dynamic>) {
      return response;
    }
    return <String, dynamic>{'ok': false, 'message': 'Format respons tidak valid'};
  }

  /// Pendaftaran Pelanggan Baru (POST /api/v1/auth/register)
  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    String? phone,
    required String password,
    String? confirmPassword,
    String deviceName = 'smart-water-flutter',
  }) async {
    final response = await _client.post(
      ApiConfig.register,
      body: {
        'name': name.trim(),
        'email': email.trim().toLowerCase(),
        'phone': phone?.trim(),
        'password': password,
        'confirmPassword': confirmPassword ?? password,
        'device_name': deviceName,
      },
      requiresAuth: false,
    );

    if (response is Map<String, dynamic>) {
      return response;
    }
    return <String, dynamic>{'ok': false, 'message': 'Format respons tidak valid'};
  }

  /// Sesi Pengguna Aktif (GET /api/v1/auth/me)
  Future<Map<String, dynamic>?> getMe() async {
    final response = await _client.get(
      ApiConfig.me,
      requiresAuth: true,
    );

    if (response is Map<String, dynamic> && response['user'] != null) {
      return response['user'] as Map<String, dynamic>;
    }
    return null;
  }

  /// Profil Pelanggan Terperinci (GET /api/v1/profile)
  Future<Map<String, dynamic>?> getProfile() async {
    final response = await _client.get(
      ApiConfig.profile,
      requiresAuth: true,
    );

    if (response is Map<String, dynamic> && response['profile'] != null) {
      return response['profile'] as Map<String, dynamic>;
    }
    return null;
  }

  /// Perbarui Kontak Profil (POST /api/v1/profile/update)
  Future<Map<String, dynamic>> updateProfile({
    String? phone,
    String? address,
  }) async {
    final response = await _client.post(
      ApiConfig.profileUpdate,
      body: {
        if (phone != null) 'phone': phone.trim(),
        if (address != null) 'address': address.trim(),
      },
      requiresAuth: true,
    );

    if (response is Map<String, dynamic>) {
      return response;
    }
    return <String, dynamic>{'ok': false};
  }

  /// Keluar dari Sesi Sanctum (POST /api/v1/auth/logout)
  Future<void> logout() async {
    try {
      await _client.post(
        ApiConfig.logout,
        requiresAuth: true,
      );
    } catch (_) {
      // Abaikan jika token di server sudah tidak valid/offline
    }
  }
}
