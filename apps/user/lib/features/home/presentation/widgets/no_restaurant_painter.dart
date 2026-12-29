import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

class NoRestaurantPainter extends CustomPainter {
  const NoRestaurantPainter();

  static const designSize = Size(180, 140);
  static const _stripes = 5;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / designSize.width, size.height / designSize.height);
    _ground(canvas);
    _shop(canvas);
    _awning(canvas);
    _pin(canvas);
  }

  void _ground(Canvas canvas) {
    canvas.drawOval(const Rect.fromLTWH(10, 112, 160, 22), Paint()..color = AmansiColors.surfaceMuted);
  }

  void _shop(Canvas canvas) {
    final wall = RRect.fromRectAndRadius(const Rect.fromLTWH(42, 58, 96, 66), const Radius.circular(6));
    canvas.drawRRect(wall, Paint()..color = AmansiColors.surface);
    canvas.drawRRect(
      wall,
      Paint()
        ..color = AmansiColors.primary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(54, 86, 24, 38), const Radius.circular(4)),
      Paint()..color = AmansiColors.primarySoft,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(88, 86, 38, 22), const Radius.circular(4)),
      Paint()..color = AmansiColors.shimmerBase,
    );
  }

  void _awning(Canvas canvas) {
    const left = 36.0;
    const top = 48.0;
    const stripeWidth = 108.0 / _stripes;
    for (var index = 0; index < _stripes; index++) {
      final stripe = RRect.fromRectAndCorners(
        Rect.fromLTWH(left + index * stripeWidth, top, stripeWidth, 28),
        bottomLeft: const Radius.circular(stripeWidth / 2),
        bottomRight: const Radius.circular(stripeWidth / 2),
      );
      canvas.drawRRect(stripe, Paint()..color = index.isEven ? AmansiColors.primary : AmansiColors.accent);
    }
  }

  void _pin(Canvas canvas) {
    const center = Offset(136, 26);
    const radius = 17.0;
    final tip = Path()
      ..moveTo(center.dx - 13, center.dy + 11)
      ..lineTo(center.dx, center.dy + 32)
      ..lineTo(center.dx + 13, center.dy + 11)
      ..close();
    final fill = Paint()..color = AmansiColors.primary;
    canvas.drawPath(tip, fill);
    canvas.drawCircle(center, radius, fill);
    canvas.drawCircle(center, 6.5, Paint()..color = AmansiColors.surface);
  }

  @override
  bool shouldRepaint(NoRestaurantPainter oldDelegate) => false;
}
