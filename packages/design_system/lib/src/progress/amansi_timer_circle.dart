import 'package:flutter/material.dart';

import '../tokens/amansi_colors.dart';
import 'timer_circle_painter.dart';

class AmansiTimerCircle extends StatelessWidget {
  const AmansiTimerCircle({
    super.key,
    required this.fraction,
    required this.label,
    required this.caption,
    this.color = AmansiColors.primarySoft,
    this.trackColor = AmansiColors.shimmerBase,
    this.textColor,
    this.size = defaultSize,
  });

  static const defaultSize = 64.0;

  final double fraction;
  final String label;
  final String caption;
  final Color color;
  final Color trackColor;
  final Color? textColor;
  final double size;

  Color get _textColor => textColor ?? (color == AmansiColors.danger ? color : AmansiColors.textPrimary);

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: CustomPaint(
      painter: TimerCirclePainter(fraction: fraction, color: color, trackColor: trackColor),
      child: Padding(
        padding: EdgeInsets.all(size * 0.17),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: size * 0.27,
                  height: 1.1,
                  fontWeight: FontWeight.w700,
                  color: _textColor,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              Text(
                caption,
                style: TextStyle(fontSize: size * 0.18, height: 1.2, color: _textColor),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
