import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'core/routes/app_routes.dart';
import 'data/providers/auth_provider.dart';
import 'data/providers/meter_provider.dart';
import 'data/providers/bill_provider.dart';
import 'data/providers/water_monitoring_provider.dart';
import 'data/providers/wallet_provider.dart';
import 'data/providers/notification_provider.dart';
import 'data/providers/complaint_provider.dart';

// 26 Screens
import 'features/auth/splash_screen.dart';
import 'features/auth/onboarding_screen.dart';
import 'features/auth/login_screen.dart';
import 'features/auth/register_screen.dart';
import 'features/auth/forgot_password_screen.dart';

import 'features/home/home_screen.dart';
import 'features/meter/report_meter_screen.dart';
import 'features/meter/scanning_meter_screen.dart';
import 'features/meter/meter_result_screen.dart';
import 'features/meter/meter_confirmation_screen.dart';

import 'features/billing/bill_screen.dart';
import 'features/billing/bill_detail_screen.dart';
import 'features/billing/bill_history_screen.dart';
import 'features/payment/payment_method_screen.dart';
import 'features/payment/payment_instruction_screen.dart';
import 'features/payment/payment_success_screen.dart';

import 'features/monitoring/customer_water_condition_screen.dart';
import 'features/profile/notification_screen.dart';
import 'features/profile/profile_screen.dart';
import 'features/profile/wallet_screen.dart';
import 'features/profile/settings_screen.dart';
import 'features/complaint/complaint_screen.dart';

import 'features/admin/admin_dashboard_screen.dart';
import 'features/monitoring/water_monitoring_dashboard_screen.dart';
import 'features/monitoring/reservoir_detail_screen.dart';
import 'features/monitoring/distribution_network_screen.dart';
import 'features/monitoring/distribution_detail_screen.dart';

class SmartWaterApp extends StatelessWidget {
  const SmartWaterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => MeterProvider()),
        ChangeNotifierProvider(create: (_) => BillProvider()),
        ChangeNotifierProvider(create: (_) => WaterMonitoringProvider()),
        ChangeNotifierProvider(create: (_) => WalletProvider()),
        ChangeNotifierProvider(create: (_) => NotificationProvider()),
        ChangeNotifierProvider(create: (_) => ComplaintProvider()),
      ],
      child: MaterialApp(
        title: 'Smart Water',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        navigatorKey: AppRoutes.navigatorKey,
        initialRoute: AppRoutes.splash,
        routes: {
          AppRoutes.splash: (context) => const SplashScreen(),
          AppRoutes.onboarding: (context) => const OnboardingScreen(),
          AppRoutes.login: (context) => const LoginScreen(),
          AppRoutes.register: (context) => const RegisterScreen(),
          AppRoutes.forgotPassword: (context) => const ForgotPasswordScreen(),
          AppRoutes.home: (context) => const HomeScreen(),
          AppRoutes.reportMeter: (context) => const ReportMeterScreen(),
          AppRoutes.scanningMeter: (context) => const ScanningMeterScreen(),
          AppRoutes.meterResult: (context) => const MeterResultScreen(),
          AppRoutes.meterConfirmation: (context) =>
              const MeterConfirmationScreen(),
          AppRoutes.bill: (context) => const BillScreen(),
          AppRoutes.billDetail: (context) => const BillDetailScreen(),
          AppRoutes.billHistory: (context) => const BillHistoryScreen(),
          AppRoutes.paymentMethod: (context) => const PaymentMethodScreen(),
          AppRoutes.paymentInstruction: (context) =>
              const PaymentInstructionScreen(),
          AppRoutes.paymentSuccess: (context) => const PaymentSuccessScreen(),
          AppRoutes.waterCondition: (context) =>
              const CustomerWaterConditionScreen(),
          AppRoutes.notification: (context) => const NotificationScreen(),
          AppRoutes.complaint: (context) => const ComplaintScreen(),
          AppRoutes.profile: (context) => const ProfileScreen(),
          AppRoutes.wallet: (context) => const WalletScreen(),
          AppRoutes.settings: (context) => const SettingsScreen(),
          AppRoutes.adminDashboard: (context) => const AdminDashboardScreen(),
          AppRoutes.waterMonitoring: (context) =>
              const WaterMonitoringDashboardScreen(),
          AppRoutes.reservoirDetail: (context) => const ReservoirDetailScreen(),
          AppRoutes.distributionNetwork: (context) =>
              const DistributionNetworkScreen(),
          AppRoutes.distributionDetail: (context) =>
              const DistributionDetailScreen(),
        },
      ),
    );
  }
}
