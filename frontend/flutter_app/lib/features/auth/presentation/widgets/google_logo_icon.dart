import 'dart:math' as math;

import 'package:flutter/material.dart';

class GoogleLogoIcon extends StatelessWidget {
  const GoogleLogoIcon({super.key, this.size = 20});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFFE0E0E0)),
      ),
      padding: EdgeInsets.all(size * 0.14),
      child: CustomPaint(
        painter: _GoogleLogoPainter(),
        size: Size.square(size * 0.72),
      ),
    );
  }
}

class _GoogleLogoPainter extends CustomPainter {
  static const _blue = Color(0xFF4285F4);
  static const _red = Color(0xFFEA4335);
  static const _yellow = Color(0xFFFBBC05);
  static const _green = Color(0xFF34A853);

  @override
  void paint(Canvas canvas, Size size) {
    final side = size.shortestSide;
    final inset = side * 0.08;
    final rect = Rect.fromLTWH(
      inset,
      inset,
      side - inset * 2,
      side - inset * 2,
    );
    final stroke = side * 0.22;

    void arc(Color color, double startDeg, double sweepDeg) {
      final paint = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.butt
        ..isAntiAlias = true;
      canvas.drawArc(
        rect,
        startDeg * math.pi / 180,
        sweepDeg * math.pi / 180,
        false,
        paint,
      );
    }

    arc(_blue, 0, 45);

    arc(_green, 45, 105);

    arc(_yellow, 150, 45);

    arc(_red, 195, 130);

    final barPaint = Paint()
      ..color = _blue
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    canvas.drawRect(
      Rect.fromLTWH(
        rect.center.dx,
        rect.center.dy - stroke / 2,
        rect.width / 2 + stroke / 2,
        stroke,
      ),
      barPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
