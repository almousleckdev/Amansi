import 'package:flutter/widgets.dart';

import '../tokens/amansi_colors.dart';

class AmansiTag extends StatelessWidget {
  const AmansiTag({super.key, required this.label, this.fontSize = 11});

  final String label;
  final double fontSize;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(color: AmansiColors.accent, borderRadius: BorderRadius.circular(6)),
    child: Padding(
      padding: EdgeInsets.symmetric(horizontal: fontSize * 0.64, vertical: fontSize * 0.28),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(color: AmansiColors.textPrimary, fontSize: fontSize, fontWeight: FontWeight.w700),
      ),
    ),
  );
}
