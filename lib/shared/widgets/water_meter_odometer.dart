import 'package:flutter/material.dart';

class WaterMeterOdometer extends StatelessWidget {
  final String digits;
  final double scale;

  const WaterMeterOdometer({super.key, required this.digits, this.scale = 1.0});

  @override
  Widget build(BuildContext context) {
    final padded = digits.padLeft(5, '0');

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: 8 * scale,
            vertical: 5 * scale,
          ),
          decoration: BoxDecoration(
            color: const Color(0xFF0F172A),
            borderRadius: BorderRadius.circular(8 * scale),
            boxShadow: const [
              BoxShadow(
                color: Colors.black26,
                blurRadius: 4,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: padded.split('').map((char) {
              return Container(
                margin: EdgeInsets.symmetric(horizontal: 2 * scale),
                width: 22 * scale,
                height: 32 * scale,
                decoration: BoxDecoration(
                  color: const Color(0xFF1E293B),
                  borderRadius: BorderRadius.circular(4 * scale),
                  border: Border.all(
                    color: const Color(0xFF334155),
                    width: 0.8,
                  ),
                ),
                alignment: Alignment.center,
                child: Text(
                  char,
                  style: TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 20 * scale,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        SizedBox(width: 8 * scale),
        Text(
          'm³',
          style: TextStyle(
            fontSize: 18 * scale,
            fontWeight: FontWeight.bold,
            color: const Color(0xFF0F172A),
          ),
        ),
      ],
    );
  }
}
