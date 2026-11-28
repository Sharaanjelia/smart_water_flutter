import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

class ReservoirTankVisual extends StatelessWidget {
  final int percentage;
  final double currentVolumeM3;
  final double capacityM3;
  final double height;

  const ReservoirTankVisual({
    super.key,
    required this.percentage,
    required this.currentVolumeM3,
    required this.capacityM3,
    this.height = 160,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF334155)),
      ),
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          // Air di dalam tangki
          FractionallySizedBox(
            heightFactor: (percentage / 100).clamp(0.05, 1.0),
            widthFactor: 1.0,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(15),
                ),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [AppColors.cyan.withOpacity(0.85), AppColors.primary],
                ),
              ),
            ),
          ),
          // Garis level & teks informasi di tengah
          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.6),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white24),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '$percentage%',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '${currentVolumeM3.toStringAsFixed(0)} / ${capacityM3.toStringAsFixed(0)} m³',
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
