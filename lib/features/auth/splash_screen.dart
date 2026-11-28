import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/constants/app_colors.dart';
import '../../core/routes/app_routes.dart';
import '../../data/providers/auth_provider.dart';
import '../../shared/widgets/smart_water_logo.dart';
import '../../shared/widgets/splash_water_wave_background.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _handleNavigation();
  }

  Future<void> _handleNavigation() async {
    final authProvider = context.read<AuthProvider>();
    final sessionFuture = authProvider.checkAuthSession();
    final delayFuture = Future.delayed(const Duration(milliseconds: 2400));

    await Future.wait([delayFuture, sessionFuture]);
    if (!mounted) return;

    final prefs = await SharedPreferences.getInstance();
    final onboardingCompleted = prefs.getBool('onboarding_completed') ?? false;

    if (authProvider.isAuthenticated) {
      final role = authProvider.role;
      if (role == 'admin' || authProvider.isAdmin || role == 'staff' || authProvider.isStaff) {
        Navigator.pushReplacementNamed(context, AppRoutes.adminDashboard);
      } else {
        Navigator.pushReplacementNamed(context, AppRoutes.home);
      }
    } else {
      if (!onboardingCompleted) {
        Navigator.pushReplacementNamed(context, AppRoutes.onboarding);
      } else {
        Navigator.pushReplacementNamed(context, AppRoutes.login);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundSplash,
      body: SafeArea(
        child: InkWell(
          onTap: _handleNavigation,
          child: Stack(
            children: [
              // Konten Tengah
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SmartWaterLogo(size: 115),
                    const SizedBox(height: 20),
                    const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Smart ',
                          style: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                            letterSpacing: -0.5,
                          ),
                        ),
                        Text(
                          'Water',
                          style: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF16A34A),
                            letterSpacing: -0.5,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Smart Self Meter Reading',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: const Text(
                        'Kelola meter air dan tagihan Anda dengan mudah.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Ombak Air Dekoratif Bawah
              const Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: SplashWaterWaveBackground(height: 200),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
