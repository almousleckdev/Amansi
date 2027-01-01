import 'package:flutter/widgets.dart';

import '../tokens/amansi_colors.dart';
import 'dashed_line_painter.dart';

class AmansiDashedLine extends StatelessWidget {
  const AmansiDashedLine({super.key, this.color = AmansiColors.textMuted});

  final Color color;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: const Size(double.infinity, 1),
    painter: DashedLinePainter(color: color),
  );
}
