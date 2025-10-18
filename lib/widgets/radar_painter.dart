import 'package:flutter/material.dart';
import 'dart:math';

class RadarPainter extends CustomPainter {
  final Animation<double> animation;
  final Color color;

  RadarPainter({required this.animation, required this.color})
      : super(repaint: animation);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    final paint = Paint()
      ..color = color.withValues(alpha: 0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    // Draw concentric circles
    for (int i = 1; i <= 3; i++) {
      canvas.drawCircle(center, radius * i / 3, paint);
    }

    // Draw cross lines
    canvas.drawLine(Offset(center.dx - radius, center.dy),
        Offset(center.dx + radius, center.dy), paint);
    canvas.drawLine(Offset(center.dx, center.dy - radius),
        Offset(center.dx, center.dy + radius), paint);

    // Draw animated radar sweep
    final sweepPaint = Paint()
      ..shader = RadialGradient(
        colors: [color.withValues(alpha: 0.5), color.withValues(alpha: 0.0)],
        stops: const [0.0, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: radius))
      ..style = PaintingStyle.fill;

    final angle = 2 * pi * animation.value;
    final path = Path()
      ..moveTo(center.dx, center.dy)
      ..lineTo(center.dx + radius * cos(angle - 0.2),
          center.dy + radius * sin(angle - 0.2))
      ..arcTo(Rect.fromCircle(center: center, radius: radius), angle - 0.2, 0.4,
          false)
      ..lineTo(center.dx, center.dy)
      ..close();

    canvas.drawPath(path, sweepPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
