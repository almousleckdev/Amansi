import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

class ExploreBadge extends StatelessWidget {
  const ExploreBadge({super.key, required this.label, required this.color, this.textColor = AmansiColors.surface});

  final String label;
  final Color color;
  final Color textColor;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: AmansiSpacing.s, vertical: 3),
    decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(8)),
    child: Text(
      label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(color: textColor, fontSize: 11, fontWeight: FontWeight.w800),
    ),
  );
}
