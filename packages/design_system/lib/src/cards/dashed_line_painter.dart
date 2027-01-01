import 'package:flutter/widgets.dart';

class DashedLinePainter extends CustomPainter {
  const DashedLinePainter({required this.color});

  static const _dash = 4.0;
  static const _gap = 3.0;

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = size.height;
    for (var start = 0.0; start < size.width; start += _dash + _gap) {
      canvas.drawLine(Offset(start, 0), Offset((start + _dash).clamp(0, size.width), 0), paint);
    }
  }

  @override
  bool shouldRepaint(DashedLinePainter oldDelegate) => oldDelegate.color != color;
}
