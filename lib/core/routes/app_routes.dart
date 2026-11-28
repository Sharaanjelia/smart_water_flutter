import 'package:flutter/material.dart';

class AppRoutes {
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  // A. Autentikasi & Onboarding
  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';

  // B. Pelaporan & Pemindaian Meter Mandiri AI-OCR
  static const String home = '/home';
  static const String reportMeter = '/report-meter';
  static const String scanningMeter = '/scanning-meter';
  static const String meterResult = '/meter-result';
  static const String meterConfirmation = '/meter-confirmation';

  // C. Tagihan & Pembayaran Xendit
  static const String bill = '/bill';
  static const String billDetail = '/bill-detail';
  static const String billHistory = '/bill-history';
  static const String paymentMethod = '/payment-method';
  static const String paymentInstruction = '/payment-instruction';
  static const String paymentSuccess = '/payment-success';

  // D. Informasi Layanan, Profil & Pengaturan
  static const String waterCondition = '/water-condition';
  static const String notification = '/notification';
  static const String complaint = '/complaint';
  static const String profile = '/profile';
  static const String wallet = '/wallet';
  static const String settings = '/settings';

  // E. Portal Petugas & Monitoring SCADA/IoT
  static const String adminDashboard = '/admin-dashboard';
  static const String waterMonitoring = '/water-monitoring';
  static const String reservoirDetail = '/reservoir-detail';
  static const String distributionNetwork = '/distribution-network';
  static const String distributionDetail = '/distribution-detail';
}
