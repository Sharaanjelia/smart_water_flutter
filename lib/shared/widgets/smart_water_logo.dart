import 'package:flutter/material.dart';

class SmartWaterLogo extends StatefulWidget {
  final double size;
  final bool showText;
  final bool isDark;
  final bool animate;

  const SmartWaterLogo({
    super.key,
    this.size = 115,
    this.showText = false,
    this.isDark = false,
    this.animate = true,
  });

  @override
  State<SmartWaterLogo> createState() => _SmartWaterLogoState();
}

class _SmartWaterLogoState extends State<SmartWaterLogo>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _floatAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    );

    _floatAnimation = Tween<double>(begin: -4.0, end: 4.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    if (widget.animate) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final droplet = AnimatedBuilder(
      animation: _floatAnimation,
      builder: (context, child) {
        return CustomPaint(
          size: Size(widget.size, widget.size),
          painter: _SmartWaterDropletPainter(
            offsetY: widget.animate ? _floatAnimation.value : 0,
          ),
        );
      },
    );

    if (!widget.showText) return droplet;

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        droplet,
        const SizedBox(width: 12),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Smart ',
              style: TextStyle(
                fontSize: widget.size * 0.28,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF0066CC),
                letterSpacing: -0.5,
              ),
            ),
            Text(
              'Water',
              style: TextStyle(
                fontSize: widget.size * 0.28,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF16A34A),
                letterSpacing: -0.5,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _SmartWaterDropletPainter extends CustomPainter {
  final double offsetY;

  _SmartWaterDropletPainter({this.offsetY = 0});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // 1. Soft radial ground shadow
    final shadowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFF0066CC).withValues(alpha: 0.18),
          Colors.transparent,
        ],
      ).createShader(
        Rect.fromCircle(
          center: Offset(w * 0.5, h * 0.94),
          radius: w * 0.35,
        ),
      );

    canvas.drawOval(
      Rect.fromLTWH(w * 0.15, h * 0.88, w * 0.7, h * 0.12),
      shadowPaint,
    );

    // 2. Full Droplet Silhouette (Blue body)
    final dropletPath = Path();
    final tipX = w * 0.5;
    final tipY = h * 0.08 + offsetY;
    final bottomY = h * 0.86 + offsetY;
    final leftBulgeX = w * 0.12;
    final rightBulgeX = w * 0.88;
    final bulgeY = h * 0.60 + offsetY;

    dropletPath.moveTo(tipX, tipY);
    dropletPath.cubicTo(
      w * 0.44,
      h * 0.22 + offsetY,
      leftBulgeX,
      bulgeY * 0.70 + offsetY * 0.3,
      leftBulgeX,
      bulgeY,
    );
    dropletPath.cubicTo(
      leftBulgeX,
      h * 0.78 + offsetY,
      w * 0.30,
      bottomY,
      tipX,
      bottomY,
    );
    dropletPath.cubicTo(
      w * 0.70,
      bottomY,
      rightBulgeX,
      h * 0.78 + offsetY,
      rightBulgeX,
      bulgeY,
    );
    dropletPath.cubicTo(
      rightBulgeX,
      bulgeY * 0.70 + offsetY * 0.3,
      w * 0.56,
      h * 0.22 + offsetY,
      tipX,
      tipY,
    );
    dropletPath.close();

    final dropletPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFF00B4D8), // Cyan top
          Color(0xFF0096C7),
          Color(0xFF0077B6),
          Color(0xFF023E8A), // Deep rich ocean blue
        ],
      ).createShader(Rect.fromLTWH(0, tipY, w, bottomY - tipY));

    canvas.drawPath(dropletPath, dropletPaint);

    // 3. Inner Fresh Emerald Green Leaf Swoosh (eco-water motif)
    final leafSwooshPath = Path();
    final leafStartX = w * 0.22;
    final leafStartY = h * 0.58 + offsetY;
    leafSwooshPath.moveTo(leafStartX, leafStartY);

    leafSwooshPath.cubicTo(
      w * 0.25,
      h * 0.78 + offsetY,
      w * 0.42,
      h * 0.86 + offsetY,
      w * 0.68,
      h * 0.82 + offsetY,
    );
    leafSwooshPath.cubicTo(
      w * 0.82,
      h * 0.78 + offsetY,
      w * 0.86,
      h * 0.64 + offsetY,
      w * 0.78,
      h * 0.52 + offsetY,
    );
    leafSwooshPath.cubicTo(
      w * 0.68,
      h * 0.60 + offsetY,
      w * 0.50,
      h * 0.70 + offsetY,
      w * 0.36,
      h * 0.58 + offsetY,
    );
    leafSwooshPath.cubicTo(
      w * 0.28,
      h * 0.52 + offsetY,
      w * 0.24,
      h * 0.54 + offsetY,
      leafStartX,
      leafStartY,
    );
    leafSwooshPath.close();

    final leafPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFF10B981), // Emerald
          Color(0xFF22C55E), // Fresh Leaf Green
          Color(0xFF16A34A), // Forest Green
        ],
      ).createShader(Rect.fromLTWH(w * 0.2, h * 0.5 + offsetY, w * 0.7, h * 0.4));

    canvas.drawPath(leafSwooshPath, leafPaint);

    // 4. White leaf rib/accent
    final leafRibPath = Path();
    leafRibPath.moveTo(w * 0.30, h * 0.70 + offsetY);
    leafRibPath.cubicTo(
      w * 0.45,
      h * 0.75 + offsetY,
      w * 0.60,
      h * 0.70 + offsetY,
      w * 0.75,
      h * 0.58 + offsetY,
    );

    final ribPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.02
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(leafRibPath, ribPaint);

    // 5. Specular highlight curve on upper-left
    final shinePath = Path();
    shinePath.moveTo(w * 0.46, h * 0.16 + offsetY);
    shinePath.cubicTo(
      w * 0.32,
      h * 0.28 + offsetY,
      w * 0.22,
      h * 0.44 + offsetY,
      w * 0.26,
      h * 0.54 + offsetY,
    );
    shinePath.cubicTo(
      w * 0.20,
      h * 0.46 + offsetY,
      w * 0.24,
      h * 0.30 + offsetY,
      w * 0.42,
      h * 0.16 + offsetY,
    );
    shinePath.close();

    final shinePaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.white.withValues(alpha: 0.85),
          Colors.white.withValues(alpha: 0.15),
        ],
      ).createShader(Rect.fromLTWH(w * 0.2, h * 0.16 + offsetY, w * 0.3, h * 0.4));

    canvas.drawPath(shinePath, shinePaint);
  }

  @override
  bool shouldRepaint(covariant _SmartWaterDropletPainter oldDelegate) {
    return oldDelegate.offsetY != offsetY;
  }
}
