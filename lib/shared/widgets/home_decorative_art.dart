import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Top-left Header Logo: Clean white droplet silhouette with fresh green leaf
class SmartWaterHeaderLogo extends StatelessWidget {
  final double size;

  const SmartWaterHeaderLogo({super.key, this.size = 38});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        size: Size(size, size),
        painter: _SmartWaterHeaderLogoPainter(),
      ),
    );
  }
}

class _SmartWaterHeaderLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // White droplet body
    final dropPath = Path()
      ..moveTo(w * 0.50, h * 0.08)
      ..cubicTo(w * 0.70, h * 0.32, w * 0.92, h * 0.58, w * 0.90, h * 0.76)
      ..cubicTo(w * 0.88, h * 0.94, w * 0.12, h * 0.94, w * 0.10, h * 0.76)
      ..cubicTo(w * 0.08, h * 0.58, w * 0.30, h * 0.32, w * 0.50, h * 0.08)
      ..close();

    canvas.drawPath(dropPath, Paint()..color = Colors.white);

    // Inner Green Leaf Swoosh
    final leafPath = Path()
      ..moveTo(w * 0.50, h * 0.44)
      ..cubicTo(w * 0.74, h * 0.52, w * 0.80, h * 0.74, w * 0.60, h * 0.86)
      ..cubicTo(w * 0.36, h * 0.84, w * 0.32, h * 0.68, w * 0.50, h * 0.44)
      ..close();

    final leafShader = const LinearGradient(
      colors: [Color(0xFF22C55E), Color(0xFF16A34A)],
    ).createShader(Rect.fromLTWH(w * 0.35, h * 0.45, w * 0.4, h * 0.4));

    canvas.drawPath(leafPath, Paint()..shader = leafShader);

    // Subtle leaf vein
    final vein = Path()
      ..moveTo(w * 0.42, h * 0.78)
      ..cubicTo(w * 0.52, h * 0.70, w * 0.58, h * 0.60, w * 0.52, h * 0.48);

    canvas.drawPath(
      vein,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.5)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Header Right Art:
/// - Fluid water wave layers
/// - Giant glowing translucent water drop
/// - Fresh green leaves surrounding the water drop
class HomeHeaderDecorativeArt extends StatelessWidget {
  final double width;
  final double height;

  const HomeHeaderDecorativeArt({
    super.key,
    this.width = 200,
    this.height = 180,
  });

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: SizedBox(
        width: width,
        height: height,
        child: CustomPaint(
          size: Size(width, height),
          painter: _HomeHeaderDecorativeArtPainter(),
        ),
      ),
    );
  }
}

class _HomeHeaderDecorativeArtPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // 1. Darker blue wave shape on right edge
    final wave1 = Path()
      ..moveTo(w * 0.55, 0)
      ..cubicTo(w * 0.65, h * 0.30, w * 0.50, h * 0.65, w * 0.60, h)
      ..lineTo(w, h)
      ..lineTo(w, 0)
      ..close();

    canvas.drawPath(
      wave1,
      Paint()..color = const Color(0xFF0072EA).withValues(alpha: 0.45),
    );

    // 2. Cyan / lighter blue wave curve
    final wave2 = Path()
      ..moveTo(w * 0.70, 0)
      ..cubicTo(w * 0.80, h * 0.40, w * 0.65, h * 0.75, w * 0.75, h)
      ..lineTo(w, h)
      ..lineTo(w, 0)
      ..close();

    final waveShader = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        const Color(0xFF0088FF).withValues(alpha: 0.4),
        const Color(0xFF00A3FF).withValues(alpha: 0.25),
      ],
    ).createShader(Rect.fromLTWH(0, 0, w, h));

    canvas.drawPath(wave2, Paint()..shader = waveShader);

    // 3. Green botanical leaves behind water drop
    // Leaf pointing top right
    final leafTopRight = Path()
      ..moveTo(w * 0.82, h * 0.52)
      ..cubicTo(w * 0.88, h * 0.35, w * 0.98, h * 0.25, w * 1.02, h * 0.20)
      ..cubicTo(w * 1.05, h * 0.38, w * 0.95, h * 0.55, w * 0.82, h * 0.52)
      ..close();

    final leafShader1 = const LinearGradient(
      colors: [Color(0xFF22C55E), Color(0xFF15803D)],
    ).createShader(Rect.fromLTWH(w * 0.82, h * 0.20, w * 0.2, h * 0.35));

    canvas.drawPath(leafTopRight, Paint()..shader = leafShader1);

    // Leaf pointing top left
    final leafTopLeft = Path()
      ..moveTo(w * 0.74, h * 0.55)
      ..cubicTo(w * 0.66, h * 0.42, w * 0.62, h * 0.28, w * 0.64, h * 0.20)
      ..cubicTo(w * 0.72, h * 0.22, w * 0.76, h * 0.35, w * 0.74, h * 0.55)
      ..close();

    final leafShader2 = const LinearGradient(
      colors: [Color(0xFF4ADE80), Color(0xFF16A34A)],
    ).createShader(Rect.fromLTWH(w * 0.62, h * 0.20, w * 0.15, h * 0.35));

    canvas.drawPath(leafTopLeft, Paint()..shader = leafShader2);

    // Leaf pointing right
    final leafRight = Path()
      ..moveTo(w * 0.84, h * 0.60)
      ..cubicTo(w * 0.94, h * 0.58, w * 1.02, h * 0.64, w * 1.05, h * 0.68)
      ..cubicTo(w * 0.98, h * 0.78, w * 0.88, h * 0.74, w * 0.84, h * 0.60)
      ..close();

    canvas.drawPath(leafRight, Paint()..color = const Color(0xFF16A34A));

    // 4. Giant Glowing Translucent Water Drop
    final dropCx = w * 0.78;
    final dropCy = h * 0.45;
    final dropW = w * 0.22;
    final dropH = h * 0.42;

    final bigDrop = Path()
      ..moveTo(dropCx, dropCy - dropH * 0.55)
      ..cubicTo(
        dropCx + dropW * 0.50,
        dropCy - dropH * 0.15,
        dropCx + dropW * 0.60,
        dropCy + dropH * 0.30,
        dropCx + dropW * 0.35,
        dropCy + dropH * 0.50,
      )
      ..cubicTo(
        dropCx + dropW * 0.10,
        dropCy + dropH * 0.62,
        dropCx - dropW * 0.35,
        dropCy + dropH * 0.62,
        dropCx - dropW * 0.45,
        dropCy + dropH * 0.42,
      )
      ..cubicTo(
        dropCx - dropW * 0.58,
        dropCy + dropH * 0.15,
        dropCx - dropW * 0.35,
        dropCy - dropH * 0.18,
        dropCx,
        dropCy - dropH * 0.55,
      )
      ..close();

    final dropShader = RadialGradient(
      center: Alignment(
        ((dropCx - dropW * 0.15) - dropCx) / dropW,
        ((dropCy - dropH * 0.15) - dropCy) / dropH,
      ),
      colors: [
        Colors.white.withValues(alpha: 0.90),
        const Color(0xFFBAE6FD).withValues(alpha: 0.80),
        const Color(0xFF38BDF8).withValues(alpha: 0.45),
      ],
    ).createShader(
      Rect.fromCircle(
        center: Offset(dropCx - dropW * 0.15, dropCy - dropH * 0.15),
        radius: dropW * 0.9,
      ),
    );

    canvas.drawPath(bigDrop, Paint()..shader = dropShader);

    // White shine highlight inside drop
    final dropShine = Path()
      ..moveTo(dropCx - dropW * 0.20, dropCy - dropH * 0.28)
      ..cubicTo(
        dropCx - dropW * 0.32,
        dropCy - dropH * 0.10,
        dropCx - dropW * 0.30,
        dropCy + dropH * 0.10,
        dropCx - dropW * 0.24,
        dropCy + dropH * 0.15,
      )
      ..cubicTo(
        dropCx - dropW * 0.26,
        dropCy + dropH * 0.05,
        dropCx - dropW * 0.28,
        dropCy - dropH * 0.10,
        dropCx - dropW * 0.16,
        dropCy - dropH * 0.24,
      )
      ..close();

    canvas.drawPath(
      dropShine,
      Paint()..color = Colors.white.withValues(alpha: 0.85),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Water Meter Graphic Illustration matching the first card on the Home Screen:
/// - Circular water meter device with metallic blue bezel
/// - Side pipe connector tubes
/// - Inner meter dial with digital readout
/// - Surrounding green botanical leaves
/// - Cyan floating water droplets
class HomeWaterMeterIllustration extends StatelessWidget {
  final double size;
  final String digits;

  const HomeWaterMeterIllustration({
    super.key,
    this.size = 110,
    this.digits = '01000',
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        size: Size(size, size),
        painter: _HomeWaterMeterPainter(digits: digits),
      ),
    );
  }
}

class _HomeWaterMeterPainter extends CustomPainter {
  final String digits;

  _HomeWaterMeterPainter({required this.digits});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w * 0.52;
    final cy = h * 0.50;
    final r = w * 0.32;

    // 1. Botanical leaves in background
    final leaf1 = Path()
      ..moveTo(w * 0.22, h * 0.70)
      ..cubicTo(w * 0.05, h * 0.60, w * 0.08, h * 0.35, w * 0.28, h * 0.32)
      ..cubicTo(w * 0.32, h * 0.48, w * 0.30, h * 0.62, w * 0.22, h * 0.70)
      ..close();

    final leafShader1 = const LinearGradient(
      colors: [Color(0xFF4ADE80), Color(0xFF22C55E)],
    ).createShader(Rect.fromLTWH(w * 0.08, h * 0.32, w * 0.2, h * 0.4));
    canvas.drawPath(leaf1, Paint()..shader = leafShader1);

    final leaf2 = Path()
      ..moveTo(w * 0.26, h * 0.78)
      ..cubicTo(w * 0.12, h * 0.75, w * 0.14, h * 0.90, w * 0.32, h * 0.92)
      ..cubicTo(w * 0.34, h * 0.85, w * 0.30, h * 0.80, w * 0.26, h * 0.78)
      ..close();
    canvas.drawPath(leaf2, Paint()..color = const Color(0xFF16A34A));

    // 2. Cyan Floating Droplets
    final drop1 = Path()
      ..moveTo(w * 0.82, h * 0.28)
      ..cubicTo(w * 0.86, h * 0.34, w * 0.86, h * 0.40, w * 0.82, h * 0.42)
      ..cubicTo(w * 0.78, h * 0.40, w * 0.78, h * 0.34, w * 0.82, h * 0.28)
      ..close();
    canvas.drawPath(drop1, Paint()..color = const Color(0xFF38BDF8));

    canvas.drawCircle(
      Offset(w * 0.78, h * 0.72),
      w * 0.032,
      Paint()..color = const Color(0xFF7DD3FC),
    );

    // 3. Pipe Connectors
    // Left pipe
    final leftPipeShader = const LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0xFF0066CC), Color(0xFF004499)],
    ).createShader(Rect.fromLTWH(cx - r - w * 0.14, cy - h * 0.08, w * 0.18, h * 0.16));

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(cx - r - w * 0.14, cy - h * 0.08, w * 0.18, h * 0.16),
        const Radius.circular(4),
      ),
      Paint()..shader = leftPipeShader,
    );

    // Left flange
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(cx - r - w * 0.15, cy - h * 0.11, w * 0.05, h * 0.22),
        const Radius.circular(3),
      ),
      Paint()..color = const Color(0xFF003388),
    );

    // Right pipe
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(cx + r - w * 0.04, cy - h * 0.08, w * 0.18, h * 0.16),
        const Radius.circular(4),
      ),
      Paint()..shader = leftPipeShader,
    );

    // Right flange
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(cx + r + w * 0.10, cy - h * 0.11, w * 0.05, h * 0.22),
        const Radius.circular(3),
      ),
      Paint()..color = const Color(0xFF003388),
    );

    // 4. Bottom mount
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(cx - w * 0.09, cy + r - h * 0.05, w * 0.18, h * 0.22),
        const Radius.circular(4),
      ),
      Paint()..color = const Color(0xFF004499),
    );

    // 5. Outer Bezel / Meter Housing
    final bezelShader = const RadialGradient(
      colors: [Color(0xFF0077EE), Color(0xFF0055BB), Color(0xFF003B82)],
      center: Alignment(-0.3, -0.3),
    ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: r * 1.2));

    canvas.drawCircle(Offset(cx, cy), r, Paint()..shader = bezelShader);

    // 6. Chrome Inner Ring
    canvas.drawCircle(
      Offset(cx, cy),
      r * 0.88,
      Paint()
        ..color = const Color(0xFF93C5FD)
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.025,
    );

    // 7. Glass Dial Face
    final glassShader = const RadialGradient(
      colors: [Colors.white, Color(0xFFF0F9FF), Color(0xFFE0F2FE)],
    ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: r * 0.84));

    canvas.drawCircle(Offset(cx, cy), r * 0.84, Paint()..shader = glassShader);

    // 8. Ticks
    const tickCount = 12;
    for (int i = 0; i < tickCount; i++) {
      final angle = (i * 360 / tickCount) * (math.pi / 180);
      final startR = r * 0.72;
      final endR = r * 0.80;
      final x1 = cx + startR * math.cos(angle);
      final y1 = cy + startR * math.sin(angle);
      final x2 = cx + endR * math.cos(angle);
      final y2 = cy + endR * math.sin(angle);
      canvas.drawLine(
        Offset(x1, y1),
        Offset(x2, y2),
        Paint()
          ..color = const Color(0xFF94A3B8)
          ..strokeWidth = 1.5
          ..strokeCap = StrokeCap.round,
      );
    }

    // 9. Digital Counter Window
    final counterW = w * 0.38;
    final counterH = h * 0.16;
    final counterX = cx - counterW / 2;
    final counterY = cy - counterH * 0.5;

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(counterX, counterY, counterW, counterH),
        const Radius.circular(3),
      ),
      Paint()..color = const Color(0xFF0F172A),
    );

    // Odometer digits preview
    final digitList = digits.padLeft(5, '0').split('');
    final digitW = counterW / 5;
    for (int i = 0; i < 5; i++) {
      final isDecimal = i >= 3;
      canvas.drawRect(
        Rect.fromLTWH(counterX + i * digitW + 0.5, counterY + 0.5, digitW - 1, counterH - 1),
        Paint()..color = isDecimal ? const Color(0xFFDC2626) : const Color(0xFF1E293B),
      );

      final textSpan = TextSpan(
        text: digitList[i],
        style: TextStyle(
          color: Colors.white,
          fontSize: counterH * 0.65,
          fontWeight: FontWeight.bold,
          fontFamily: 'monospace',
        ),
      );
      final textPainter = TextPainter(
        text: textSpan,
        textDirection: TextDirection.ltr,
      )..layout();

      textPainter.paint(
        canvas,
        Offset(
          counterX + i * digitW + (digitW - textPainter.width) / 2,
          counterY + (counterH - textPainter.height) / 2,
        ),
      );
    }

    // 10. Center spinner star
    canvas.drawCircle(
      Offset(cx, cy + r * 0.42),
      r * 0.14,
      Paint()..color = const Color(0xFFDC2626),
    );
    canvas.drawCircle(
      Offset(cx, cy + r * 0.42),
      r * 0.05,
      Paint()..color = Colors.white,
    );
  }

  @override
  bool shouldRepaint(covariant _HomeWaterMeterPainter oldDelegate) =>
      oldDelegate.digits != digits;
}

