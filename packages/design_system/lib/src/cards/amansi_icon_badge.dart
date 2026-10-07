import 'package:flutter/material.dart';
import '../icons/amansi_icon_data.dart';
import '../icons/amansi_icon.dart';
import '../tokens/amansi_colors.dart';

class AmansiIconBadge extends StatelessWidget {
  const AmansiIconBadge({super.key, required this.icon, this.size = 40, this.color = AmansiColors.primary});

  final AmansiIconData icon;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color.withValues(alpha: 0.1)),
      child: Center(child: AmansiIcon(icon, color: color, size: size * 0.5)),
    );
  }
}
