import 'package:flutter/material.dart';

class OnboardingPhotoMeterIllustration extends StatelessWidget {
  const OnboardingPhotoMeterIllustration({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 290,
      width: double.infinity,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Background ambient soft aura & botanical foliage
          CustomPaint(
            size: const Size(double.infinity, 290),
            painter: _FoliageBackgroundPainter(),
          ),

          // Smartphone with Water Meter
          SizedBox(
            width: 170,
            height: 260,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Hands holding the phone
                CustomPaint(
                  size: const Size(170, 260),
                  painter: _HandsHoldingPhonePainter(),
                ),

                // Phone Frame
                Container(
                  width: 135,
                  height: 240,
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E293B),
                    borderRadius: BorderRadius.circular(26),
                    border: Border.all(color: const Color(0xFF0F172A), width: 3),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.25),
                        blurRadius: 18,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.all(5),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      gradient: const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0xFFF8FAFC), Color(0xFFE2E8F0)],
                      ),
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // Speaker pill
                        Positioned(
                          top: 4,
                          child: Container(
                            width: 28,
                            height: 4,
                            decoration: BoxDecoration(
                              color: const Color(0xFF0F172A),
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ),

                        // Meter inside phone screen
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 96,
                              height: 96,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: const Color(0xFF0284C7),
                                border: Border.all(
                                  color: const Color(0xFF0369A1),
                                  width: 5,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.2),
                                    blurRadius: 6,
                                  ),
                                ],
                              ),
                              child: Center(
                                child: Container(
                                  width: 74,
                                  height: 74,
                                  decoration: const BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Colors.white,
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Text(
                                        'PDAM',
                                        style: TextStyle(
                                          fontSize: 8,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFF64748B),
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Container(
                                        decoration: BoxDecoration(
                                          color: const Color(0xFF0F172A),
                                          borderRadius:
                                              BorderRadius.circular(3),
                                        ),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 4,
                                          vertical: 2,
                                        ),
                                        child: const Text(
                                          '000108',
                                          style: TextStyle(
                                            fontSize: 9,
                                            fontWeight: FontWeight.w900,
                                            color: Colors.white,
                                            letterSpacing: 1,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Container(
                                        width: 10,
                                        height: 10,
                                        decoration: const BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: Color(0xFF0284C7),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FoliageBackgroundPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Ambient radial aura
    final auraPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFFE0F2FE).withValues(alpha: 0.8),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(
        center: Offset(w * 0.5, h * 0.5),
        radius: w * 0.45,
      ));

    canvas.drawCircle(Offset(w * 0.5, h * 0.5), w * 0.45, auraPaint);

    // Leaves on left and right
    _drawLeafCluster(canvas, w * 0.20, h * 0.65, true);
    _drawLeafCluster(canvas, w * 0.80, h * 0.65, false);
  }

  void _drawLeafCluster(Canvas canvas, double cx, double cy, bool isLeft) {
    final dir = isLeft ? -1.0 : 1.0;
    final leafPaint = Paint()..color = const Color(0xFF86EFAC);

    final path = Path()
      ..moveTo(cx, cy)
      ..quadraticBezierTo(cx + dir * 30, cy - 40, cx + dir * 60, cy - 20)
      ..quadraticBezierTo(cx + dir * 25, cy + 10, cx, cy)
      ..close();

    canvas.drawPath(path, leafPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _HandsHoldingPhonePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final handPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFFFEDD5), Color(0xFFFED7AA)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Rect.fromLTWH(0, 0, w, h));

    // Left hand thumb
    final leftHand = Path()
      ..moveTo(0, h * 0.70)
      ..cubicTo(w * 0.08, h * 0.66, w * 0.16, h * 0.62, w * 0.18, h * 0.52)
      ..cubicTo(w * 0.18, h * 0.46, w * 0.08, h * 0.44, w * 0.02, h * 0.46)
      ..lineTo(0, h * 0.70)
      ..close();
    canvas.drawPath(leftHand, handPaint);

    // Right hand thumb
    final rightHand = Path()
      ..moveTo(w, h * 0.70)
      ..cubicTo(w * 0.92, h * 0.66, w * 0.84, h * 0.62, w * 0.82, h * 0.52)
      ..cubicTo(w * 0.82, h * 0.46, w * 0.92, h * 0.44, w * 0.98, h * 0.46)
      ..lineTo(w, h * 0.70)
      ..close();
    canvas.drawPath(rightHand, handPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class OnboardingOCRIllustration extends StatefulWidget {
  const OnboardingOCRIllustration({super.key});

  @override
  State<OnboardingOCRIllustration> createState() =>
      _OnboardingOCRIllustrationState();
}

class _OnboardingOCRIllustrationState extends State<OnboardingOCRIllustration>
    with SingleTickerProviderStateMixin {
  late AnimationController _laserController;

  @override
  void initState() {
    super.initState();
    _laserController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _laserController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 290,
      width: double.infinity,
      child: Center(
        child: Container(
          width: 250,
          height: 220,
          decoration: BoxDecoration(
            color: const Color(0xFF0F172A),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF0284C7).withValues(alpha: 0.25),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Stack(
            children: [
              // HUD Corners
              CustomPaint(
                size: const Size(250, 220),
                painter: _HudCornersPainter(),
              ),

              // Odometer digits preview in center
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E293B),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: const Color(0xFF00B7DC),
                          width: 2,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _buildDigitBox('0'),
                          _buildDigitBox('1'),
                          _buildDigitBox('0'),
                          _buildDigitBox('0'),
                          _buildDigitBox('0', isRed: true),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF16A34A).withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: const Color(0xFF16A34A)),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.check_circle,
                              size: 14, color: Color(0xFF22C55E)),
                          SizedBox(width: 6),
                          Text(
                            'AI Terverifikasi: 1000 m³',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF4ADE80),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Animated Laser beam
              AnimatedBuilder(
                animation: _laserController,
                builder: (context, child) {
                  return Positioned(
                    top: 40 + (_laserController.value * 120),
                    left: 20,
                    right: 20,
                    child: Container(
                      height: 2,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [
                            Colors.transparent,
                            Color(0xFFEF4444),
                            Colors.transparent,
                          ],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFEF4444)
                                .withValues(alpha: 0.8),
                            blurRadius: 8,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDigitBox(String digit, {bool isRed = false}) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 3),
      width: 26,
      height: 36,
      decoration: BoxDecoration(
        color: isRed ? const Color(0xFFDC2626) : const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: Colors.white24),
      ),
      child: Center(
        child: Text(
          digit,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}

class _HudCornersPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final p = Paint()
      ..color = const Color(0xFF00B7DC)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    const len = 18.0;

    // Top-left
    canvas.drawLine(const Offset(16, 16), const Offset(16 + len, 16), p);
    canvas.drawLine(const Offset(16, 16), const Offset(16, 16 + len), p);

    // Top-right
    canvas.drawLine(Offset(w - 16, 16), Offset(w - 16 - len, 16), p);
    canvas.drawLine(Offset(w - 16, 16), Offset(w - 16, 16 + len), p);

    // Bottom-left
    canvas.drawLine(Offset(16, h - 16), Offset(16 + len, h - 16), p);
    canvas.drawLine(Offset(16, h - 16), Offset(16, h - 16 - len), p);

    // Bottom-right
    canvas.drawLine(Offset(w - 16, h - 16), Offset(w - 16 - len, h - 16), p);
    canvas.drawLine(Offset(w - 16, h - 16), Offset(w - 16, h - 16 - len), p);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class OnboardingBillIllustration extends StatelessWidget {
  const OnboardingBillIllustration({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 290,
      width: double.infinity,
      child: Center(
        child: Container(
          width: 230,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF0066E0).withValues(alpha: 0.15),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
            ],
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0066E0).withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.water_drop,
                            size: 16, color: Color(0xFF0066E0)),
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'Tagihan Air',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF16A34A).withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'LUNAS',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF16A34A),
                      ),
                    ),
                  ),
                ],
              ),
              const Divider(height: 24, color: Color(0xFFF1F5F9)),
              _buildBillRow('Pemakaian', '19 m³'),
              const SizedBox(height: 8),
              _buildBillRow('Tarif Air', 'Rp 148.200'),
              const SizedBox(height: 8),
              _buildBillRow('Abodemen', 'Rp 2.600'),
              const Divider(height: 20, color: Color(0xFFF1F5F9)),
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Total Bayar',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                  Text(
                    'Rp 150.800',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF0066E0),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBillRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Color(0xFF1E293B),
          ),
        ),
      ],
    );
  }
}

