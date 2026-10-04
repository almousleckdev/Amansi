import 'package:flutter/material.dart';
import '../icons/amansi_icons.dart';
import '../tokens/amansi_colors.dart';
import 'amansi_icon_button.dart';

class AmansiCircleButton extends StatelessWidget {
  const AmansiCircleButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.circleKey,
    this.tooltip,
    this.backgroundColor = Colors.black45,
    this.iconColor = AmansiColors.surface,
    this.iconSize = 24,
  });

  final AmansiIconData icon;
  final VoidCallback? onPressed;
  final Key? circleKey;
  final String? tooltip;
  final Color backgroundColor;
  final Color iconColor;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      key: circleKey,
      decoration: BoxDecoration(shape: BoxShape.circle, color: backgroundColor),
      child: AmansiIconButton(icon: icon, color: iconColor, size: iconSize, tooltip: tooltip, onPressed: onPressed),
    );
  }
}
