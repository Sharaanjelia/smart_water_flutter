import 'package:flutter/material.dart';

class SplashWaterWaveBackground extends StatelessWidget {
  final double height;

  const SplashWaterWaveBackground({super.key, this.height = 220});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: height,
      child: CustomPaint(
        painter: _SplashWavePainter(),
      ),
    );
  }
}

class _SplashWavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // 1. Back wave (Soft light blue)
    final backWave = Path()
      ..moveTo(0, h * 0.45)
      ..cubicTo(w * 0.25, h * 0.35, w * 0.50, h * 0.60, w * 0.75, h * 0.40)
      ..cubicTo(w * 0.88, h * 0.30, w * 0.95, h * 0.32, w, h * 0.38)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();

    final backPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          const Color(0xFFBAE6FD).withValues(alpha: 0.55),
          const Color(0xFF7DD3FC).withValues(alpha: 0.70),
        ],
      ).createShader(Rect.fromLTWH(0, h * 0.3, w, h * 0.7));

    canvas.drawPath(backWave, backPaint);

    // 2. Middle wave (Sky blue)
    final midWave = Path()
      ..moveTo(0, h * 0.60)
      ..cubicTo(w * 0.20, h * 0.50, w * 0.45, h * 0.72, w * 0.70, h * 0.56)
      ..cubicTo(w * 0.85, h * 0.46, w * 0.95, h * 0.52, w, h * 0.55)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();

    final midPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFF38BDF8),
          Color(0xFF0284C7),
        ],
      ).createShader(Rect.fromLTWH(0, h * 0.45, w, h * 0.55));

    canvas.drawPath(midWave, midPaint);

    // 3. Front wave (Deep rich ocean blue)
    final frontWave = Path()
      ..moveTo(0, h * 0.76)
      ..cubicTo(w * 0.18, h * 0.68, w * 0.40, h * 0.85, w * 0.65, h * 0.70)
      ..cubicTo(w * 0.82, h * 0.60, w * 0.92, h * 0.68, w, h * 0.72)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();

    final frontPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFF0284C7),
          Color(0xFF0369A1),
          Color(0xFF075985),
        ],
      ).createShader(Rect.fromLTWH(0, h * 0.6, w, h * 0.4));

    canvas.drawPath(frontWave, frontPaint);

    // 4. Botanical green leaves sprouting from bottom-right
    final plantBaseX = w * 0.78;
    final plantBaseY = h * 0.96;

    _drawLeaf(
      canvas: canvas,
      startX: plantBaseX,
      startY: plantBaseY,
      tipX: w * 0.60,
      tipY: h * 0.62,
      belly1X: w * 0.64,
      belly1Y: h * 0.80,
      belly2X: w * 0.72,
      belly2Y: h * 0.68,
      fillColor: const Color(0xFF16A34A),
      highlightColor: const Color(0xFF22C55E),
    );

    _drawLeaf(
      canvas: canvas,
      startX: plantBaseX + w * 0.04,
      startY: plantBaseY,
      tipX: w * 0.72,
      tipY: h * 0.52,
      belly1X: w * 0.70,
      belly1Y: h * 0.70,
      belly2X: w * 0.80,
      belly2Y: h * 0.65,
      fillColor: const Color(0xFF15803D),
      highlightColor: const Color(0xFF4ADE80),
    );

    _drawLeaf(
      canvas: canvas,
      startX: plantBaseX + w * 0.06,
      startY: plantBaseY,
      tipX: w * 0.88,
      tipY: h * 0.58,
      belly1X: w * 0.80,
      belly1Y: h * 0.76,
      belly2X: w * 0.90,
      belly2Y: h * 0.70,
      fillColor: const Color(0xFF16A34A),
      highlightColor: const Color(0xFF22C55E),
    );

    _drawLeaf(
      canvas: canvas,
      startX: plantBaseX + w * 0.08,
      startY: plantBaseY,
      tipX: w * 0.96,
      tipY: h * 0.72,
      belly1X: w * 0.88,
      belly1Y: h * 0.85,
      belly2X: w * 0.96,
      belly2Y: h * 0.80,
      fillColor: const Color(0xFF15803D),
      highlightColor: const Color(0xFF10B981),
    );
  }

  void _drawLeaf({
    required Canvas canvas,
    required double startX,
    required double startY,
    required double tipX,
    required double tipY,
    required double belly1X,
    required double belly1Y,
    required double belly2X,
    required double belly2Y,
    required Color fillColor,
    required Color highlightColor,
  }) {
    final path = Path()
      ..moveTo(startX, startY)
      ..quadraticBezierTo(belly1X, belly1Y, tipX, tipY)
      ..quadraticBezierTo(belly2X, belly2Y, startX, startY)
      ..close();

    final paint = Paint()
      ..shader = LinearGradient(
        colors: [highlightColor, fillColor],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Rect.fromLTRB(
        tipX < startX ? tipX : startX,
        tipY,
        tipX > startX ? tipX : startX,
        startY,
      ));

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

