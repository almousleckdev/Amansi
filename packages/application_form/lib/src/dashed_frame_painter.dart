import 'package:flutter/widgets.dart';

class DashedFramePainter extends CustomPainter {
  const DashedFramePainter({required this.color, required this.radius});

  static const _dash = 4.0;
  static const _gap = 3.0;

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final frame = Path()..addRRect(RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius)));
    for (final metric in frame.computeMetrics()) {
      for (var start = 0.0; start < metric.length; start += _dash + _gap) {
        canvas.drawPath(metric.extractPath(start, start + _dash), paint);
      }
    }
  }

  @override
  bool shouldRepaint(DashedFramePainter oldDelegate) => oldDelegate.color != color || oldDelegate.radius != radius;
}
