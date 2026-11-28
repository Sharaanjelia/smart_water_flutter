import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_water_flutter/core/network/api_config.dart';
import 'package:smart_water_flutter/core/network/api_exception.dart';
import 'package:smart_water_flutter/core/storage/token_storage.dart';
import 'package:smart_water_flutter/data/models/user_model.dart';
import 'package:smart_water_flutter/data/repositories/auth_repository.dart';
import 'package:smart_water_flutter/data/services/auth_api_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  HttpOverrides.global = null;
  SharedPreferences.setMockInitialValues({});

  setUpAll(() {
    // Pastikan diarahkan ke Apache XAMPP lokal
    ApiConfig.setBaseUrl('http://127.0.0.1/smart-water/public/api/v1');
  });

  group('A. TokenStorage & Model Serialization', () {
    test('Simpan dan ambil token dari TokenStorage', () async {
      final storage = TokenStorage();
      await storage.clearAuth();

      expect(await storage.hasToken(), isFalse);

      await storage.saveToken('test_sanctum_token_123');
      expect(await storage.hasToken(), isTrue);
      expect(await storage.getToken(), equals('test_sanctum_token_123'));

      await storage.saveUser({
        'id': 3,
        'name': 'Budi Santoso',
        'email': 'budi.santoso@warga.payakumbuh.go.id',
        'role': 'customer',
      });

      final user = await storage.getUser();
      expect(user, isNotNull);
      expect(user!['name'], equals('Budi Santoso'));
      expect(await storage.getRole(), equals('customer'));

      await storage.clearAuth();
      expect(await storage.hasToken(), isFalse);
      expect(await storage.getToken(), isNull);
    });

    test('UserModel mampu parsing format JSON Laravel UserProfileResource', () {
      final laravelResource = {
        'id': '3',
        'user_id': 3,
        'name': 'Budi Santoso',
        'fullName': 'Budi Santoso',
        'email': 'budi.santoso@warga.payakumbuh.go.id',
        'phone': '0812-7389-4902',
        'phoneNumber': '0812-7389-4902',
        'role': 'customer',
        'isAdmin': false,
        'customerId': '1234567890',
        'meterNumber': '01000',
        'tariffCategory': '2A - Rumah Tangga Mandiri',
        'address': 'Jl. Tan Malaka No. 42, Kota Payakumbuh',
        'zone': 'DIST-A Sektor Utara',
      };

      final user = UserModel.fromMap(laravelResource);
      expect(user.uid, equals('3'));
      expect(user.fullName, equals('Budi Santoso'));
      expect(user.role, equals('customer'));
      expect(user.isAdmin, isFalse);
      expect(user.isCustomer, isTrue);
      expect(user.isStaff, isFalse);
      expect(user.customerId, equals('1234567890'));
      expect(user.meterNumber, equals('01000'));
    });
  });

  group('B. Integrasi Otentikasi Laravel 12 Sanctum (Live API)', () {
    late AuthApiService authService;
    late AuthRepository authRepo;
    late TokenStorage tokenStorage;

    setUp(() {
      authService = AuthApiService();
      authRepo = AuthRepository();
      tokenStorage = TokenStorage();
    });

    test('1. Login Customer (Budi Santoso) via ID Pelanggan / Email', () async {
      await tokenStorage.clearAuth();

      final result = await authService.login(
        identifier: '1234567890',
        password: 'Pelanggan123!',
      );

      expect(result['ok'], isTrue);
      expect(result['token'], isNotNull);
      expect(result['token_type'], equals('Bearer'));
      expect(result['role'], equals('customer'));

      final user = UserModel.fromMap(result['user'] as Map<String, dynamic>);
      expect(user.role, equals('customer'));
      expect(user.isAdmin, isFalse);
      expect(user.isCustomer, isTrue);
    });

    test('2. Login Super Admin (Ir. Hendra Pratama, S.T.)', () async {
      final result = await authService.login(
        identifier: 'admin@tirtasago.id',
        password: 'Admin123!',
      );

      expect(result['ok'], isTrue);
      expect(result['role'], equals('admin'));

      final user = UserModel.fromMap(result['user'] as Map<String, dynamic>);
      expect(user.role, equals('admin'));
      expect(user.isAdmin, isTrue);
      expect(user.isStaff, isFalse);
    });

    test('3. Login Koordinator SCADA (Ahmad Pratama, S.T.) - Pastikan Role Admin', () async {
      final result = await authService.login(
        identifier: 'ahmad.pratama@tirtasago.id',
        password: 'Petugas123!',
      );

      expect(result['ok'], isTrue);
      expect(result['role'], equals('admin'));

      final user = UserModel.fromMap(result['user'] as Map<String, dynamic>);
      expect(user.role, equals('admin'));
      expect(user.isAdmin, isTrue);
    });

    test('4. Login Petugas TRC (Dedi Kurniawan, A.Md.) - Role Staff', () async {
      final result = await authService.login(
        identifier: 'dedi.teknisi@tirtasago.id',
        password: 'Petugas123!',
      );

      expect(result['ok'], isTrue);
      expect(result['role'], equals('staff'));

      final user = UserModel.fromMap(result['user'] as Map<String, dynamic>);
      expect(user.role, equals('staff'));
      expect(user.isStaff, isTrue);
    });

    test('5. Validasi Sesi Aktif via GET /api/v1/auth/me', () async {
      // Login sebagai Budi Santoso
      final loginUser = await authRepo.login('1234567890', 'Pelanggan123!');
      expect(loginUser.customerId, equals('1234567890'));

      // Cek sesi via checkAuthSession (GET /api/v1/auth/me)
      final sessionUser = await authRepo.checkAuthSession();
      expect(sessionUser, isNotNull);
      expect(sessionUser!.name, equals('Budi Santoso'));
      expect(sessionUser.role, equals('customer'));
    });

    test('6. Logout & Pencabutan Token (POST /api/v1/auth/logout)', () async {
      // Pastikan ada sesi login
      await authRepo.login('1234567890', 'Pelanggan123!');
      expect(await tokenStorage.hasToken(), isTrue);

      // Jalankan logout
      await authRepo.logout();
      expect(await tokenStorage.hasToken(), isFalse);

      // Setelah logout, checkAuthSession mengembalikan null
      final sessionAfterLogout = await authRepo.checkAuthSession();
      expect(sessionAfterLogout, isNull);
    });

    test('7. Penanganan Kredensial Salah (HTTP 401)', () async {
      expect(
        () async => await authService.login(
          identifier: '1234567890',
          password: 'PasswordSalahTotal!',
        ),
        throwsA(isA<ApiException>()),
      );
    });
  });
}
