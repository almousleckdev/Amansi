import 'dart:math' as math;

import 'package:flutter/rendering.dart';

class TimerCirclePainter extends CustomPainter {
  const TimerCirclePainter({required this.fraction, required this.color, required this.trackColor});

  static const _strokeWidth = 5.0;
  static const _top = -math.pi / 2;

  final double fraction;
  final Color color;
  final Color trackColor;

  double get sweep => fraction.clamp(0.0, 1.0) * 2 * math.pi;

  @override
  void paint(Canvas canvas, Size size) {
    final area = (Offset.zero & size).deflate(_strokeWidth / 2);
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = _strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawOval(area, stroke..color = trackColor);
    if (sweep > 0) canvas.drawArc(area, _top, sweep, false, stroke..color = color);
  }

  @override
  bool shouldRepaint(TimerCirclePainter oldDelegate) =>
      oldDelegate.fraction != fraction || oldDelegate.color != color || oldDelegate.trackColor != trackColor;
}
