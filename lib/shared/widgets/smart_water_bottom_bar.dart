import 'package:flutter/material.dart';
import '../../core/routes/app_routes.dart';

/// Navigation tabs matching the app design:
/// 0: Beranda | 1: Tagihan | 2: Lacak Meter | 3: Notifikasi | 4: Profil
class SmartWaterBottomBar extends StatelessWidget {
  final int currentIndex;
  final bool hasNotificationDot;

  const SmartWaterBottomBar({
    super.key,
    required this.currentIndex,
    this.hasNotificationDot = true,
  });

  void _onTap(BuildContext context, int index) {
    if (index == currentIndex) return;
    switch (index) {
      case 0:
        Navigator.pushReplacementNamed(context, AppRoutes.home);
        break;
      case 1:
        Navigator.pushReplacementNamed(context, AppRoutes.bill);
        break;
      case 2:
        Navigator.pushReplacementNamed(context, AppRoutes.reportMeter);
        break;
      case 3:
        Navigator.pushReplacementNamed(context, AppRoutes.notification);
        break;
      case 4:
        Navigator.pushReplacementNamed(context, AppRoutes.profile);
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 16,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(
                context,
                index: 0,
                icon: Icons.home_rounded,
                label: 'Beranda',
                hasDot: false,
              ),
              _buildNavItem(
                context,
                index: 1,
                icon: Icons.receipt_long_rounded,
                label: 'Tagihan',
                hasDot: false,
              ),
              _buildNavItem(
                context,
                index: 2,
                icon: Icons.camera_alt_rounded,
                label: 'Lacak Meter',
                hasDot: false,
              ),
              _buildNavItem(
                context,
                index: 3,
                icon: Icons.notifications_rounded,
                label: 'Notifikasi',
                hasDot: hasNotificationDot,
              ),
              _buildNavItem(
                context,
                index: 4,
                icon: Icons.person_rounded,
                label: 'Profil',
                hasDot: false,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(
    BuildContext context, {
    required int index,
    required IconData icon,
    required String label,
    required bool hasDot,
  }) {
    final isSelected = index == currentIndex;
    const activeBlue = Color(0xFF0066CC);
    const inactiveGray = Color(0xFF94A3B8);

    return Expanded(
      child: InkWell(
        onTap: () => _onTap(context, index),
        splashColor: activeBlue.withValues(alpha: 0.1),
        highlightColor: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Icon(
                    icon,
                    size: 24,
                    color: isSelected ? activeBlue : inactiveGray,
                  ),
                  if (hasDot)
                    Positioned(
                      top: -2,
                      right: -3,
                      child: Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: const Color(0xFFEF4444),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 1.2),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  color: isSelected ? activeBlue : inactiveGray,
                  letterSpacing: -0.1,
                ),
              ),
              const SizedBox(height: 4),
            // Horizontal blue rounded indicator pill matching native Jetpack Compose
            if (isSelected)
              Container(
                width: 18,
                height: 3,
                decoration: BoxDecoration(
                  color: activeBlue,
                  borderRadius: BorderRadius.circular(2),
                ),
              )
            else
              const SizedBox(height: 3),
          ],
        ),
      ),
    ),
  );
}
}
