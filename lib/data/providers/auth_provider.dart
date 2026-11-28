import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../repositories/auth_repository.dart';

class AuthProvider extends ChangeNotifier {
  final AuthRepository _repo = AuthRepository();

  UserModel? get currentUser => _repo.currentUser;
  bool get isAuthenticated => _repo.currentUser != null;
  bool get isAdmin => _repo.currentUser?.isAdmin ?? false;
  bool get isStaff => _repo.currentUser?.isStaff ?? false;
  bool get isCustomer => _repo.currentUser?.isCustomer ?? false;
  String get role => _repo.currentUser?.role ?? 'customer';

  List<UserModel> _allCustomers = [];
  List<UserModel> get allCustomers => _allCustomers;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  void setMockUser(UserModel? user) {
    _repo.setCurrentUserForTesting(user);
    notifyListeners();
  }

  void init() {
    _repo.observeAllCustomers((customers) {
      _allCustomers = customers;
      notifyListeners();
    });
  }

  /// Memvalidasi sesi Sanctum yang tersimpan di background
  Future<bool> checkAuthSession() async {
    _isLoading = true;
    notifyListeners();
    try {
      final user = await _repo.checkAuthSession();
      _isLoading = false;
      notifyListeners();
      return user != null;
    } catch (_) {
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Login Pengguna via Laravel Sanctum
  Future<bool> login(String identifier, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await _repo.login(identifier, password);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString().replaceFirst(RegExp(r'^Exception:\s*'), '');
      notifyListeners();
      return false;
    }
  }

  /// Pendaftaran Pelanggan Baru
  Future<bool> register({
    required String fullName,
    required String meterNumber,
    required String phoneNumber,
    required String address,
    required String pin,
    String zone = 'DIST-A',
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await _repo.register(
        fullName: fullName,
        meterNumber: meterNumber,
        phoneNumber: phoneNumber,
        address: address,
        pin: pin,
        zone: zone,
      );
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString().replaceFirst(RegExp(r'^Exception:\s*'), '');
      notifyListeners();
      return false;
    }
  }

  /// Keluar dari sesi akun dan hapus Bearer Token
  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();
    try {
      await _repo.logout();
    } catch (_) {}
    _isLoading = false;
    notifyListeners();
  }

  /// Sinkronisasi ulang data profil pengguna dari Laravel API
  Future<void> refreshProfile() async {
    _isLoading = true;
    notifyListeners();
    try {
      await _repo.checkAuthSession();
    } catch (_) {}
    _isLoading = false;
    notifyListeners();
  }

  /// Memperbarui kontak dan alamat profil pelanggan ke Laravel API
  Future<bool> updateProfile({String? phone, String? address}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final success =
          await _repo.updateProfile(phone: phone, address: address);
      _isLoading = false;
      notifyListeners();
      return success;
    } catch (e) {
      _isLoading = false;
      _errorMessage =
          e.toString().replaceFirst(RegExp(r'^Exception:\s*'), '');
      notifyListeners();
      return false;
    }
  }
}
