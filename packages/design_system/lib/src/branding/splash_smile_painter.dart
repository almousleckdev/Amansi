import 'package:flutter/rendering.dart';

import '../tokens/amansi_colors.dart';

class SplashSmilePainter extends CustomPainter {
  const SplashSmilePainter({required this.progress});

  static const _strokeWidth = 4.0;

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;
    const inset = _strokeWidth / 2;
    final smile = Path()
      ..moveTo(inset, inset)
      ..cubicTo(
        size.width * 0.28,
        size.height - inset,
        size.width * 0.72,
        size.height - inset,
        size.width - inset,
        inset,
      );
    final line = smile.computeMetrics().first;
    canvas.drawPath(
      line.extractPath(0, line.length * progress),
      Paint()
        ..color = AmansiColors.accent
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = _strokeWidth,
    );
  }

  @override
  bool shouldRepaint(SplashSmilePainter oldDelegate) => oldDelegate.progress != progress;
}
