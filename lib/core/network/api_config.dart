import 'dart:io' show Platform;
import 'package:flutter/foundation.dart';

class ApiConfig {
  ApiConfig._();

  // Base URL default menyesuaikan platform:
  // - Android Emulator: 10.0.2.2
  // - Windows / iOS Simulator / Web: 127.0.0.1 / localhost
  static String? _customBaseUrl;

  static String get defaultBaseUrl {
    if (kIsWeb) {
      return 'http://127.0.0.1/smart-water/public/api/v1';
    }
    try {
      if (Platform.isAndroid) {
        return 'http://10.0.2.2/smart-water/public/api/v1';
      }
    } catch (_) {}
    return 'http://127.0.0.1/smart-water/public/api/v1';
  }

  static String get baseUrl => _customBaseUrl ?? defaultBaseUrl;

  static void setBaseUrl(String url) {
    _customBaseUrl = url.trim().replaceAll(RegExp(r'/+$'), '');
  }

  static void resetBaseUrl() {
    _customBaseUrl = null;
  }

  // Timeout standard komunikasi API
  static const Duration timeoutDuration = Duration(seconds: 15);

  // Endpoint Rute Laravel V1 (routes/api.php)
  // 1. Autentikasi
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String logout = '/auth/logout';
  static const String me = '/auth/me';

  // 2. Profil
  static const String profile = '/profile';
  static const String profileUpdate = '/profile/update';

  // 3. Tagihan & Pembayaran
  static const String bills = '/bills';
  static const String billsActive = '/bills/active';
  static const String payments = '/payments';

  // 4. Lapor Meter AI-OCR
  static const String meterReports = '/meter-reports';
  static const String meterReportsValidate = '/meter-reports/validate';

  // 5. Layanan & Pengaduan
  static const String complaints = '/complaints';

  // 6. Notifikasi & Pengumuman
  static const String notifications = '/notifications';
  static const String notificationMarkAllRead = '/notifications/mark-all-read';
  static const String announcements = '/announcements';

  // 7. Wawasan Air & Tantangan
  static const String articles = '/articles';
  static const String challenges = '/challenges';
}
