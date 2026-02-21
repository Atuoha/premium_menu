import 'package:flutter/material.dart';

class AngledLinePainter extends CustomPainter {
  final Offset startPixel;
  final Offset endPixel;

  AngledLinePainter({required this.startPixel, required this.endPixel});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.9)
      ..strokeWidth = 2.0
      ..strokeJoin = StrokeJoin.miter
      ..style = PaintingStyle.stroke;

    final path = Path();
    path.moveTo(startPixel.dx, startPixel.dy);

    final double midY = (startPixel.dy + endPixel.dy) / 2;
    path.lineTo(startPixel.dx, midY);
    path.lineTo(endPixel.dx, midY);
    path.lineTo(endPixel.dx, endPixel.dy);

    canvas.drawPath(path, paint);

    final dotPaint = Paint()..color = Colors.white;
    canvas.drawCircle(endPixel, 3.5, dotPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
