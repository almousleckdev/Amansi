import 'package:flutter/material.dart';
import '../icons/amansi_icon_data.dart';
import '../icons/amansi_icon.dart';
import '../tokens/amansi_colors.dart';
import 'amansi_icon_button.dart';
import 'amansi_tappable.dart';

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
    this.diameter,
  });

  final AmansiIconData icon;
  final VoidCallback? onPressed;
  final Key? circleKey;
  final String? tooltip;
  final Color backgroundColor;
  final Color iconColor;
  final double iconSize;
  final double? diameter;

  @override
  Widget build(BuildContext context) {
    final size = diameter;
    final decoration = BoxDecoration(shape: BoxShape.circle, color: backgroundColor);
    if (size == null) {
      return DecoratedBox(
        key: circleKey,
        decoration: decoration,
        child: AmansiIconButton(icon: icon, color: iconColor, size: iconSize, tooltip: tooltip, onPressed: onPressed),
      );
    }
    return Semantics(
      label: tooltip,
      button: true,
      child: AmansiTappable(
        onTap: onPressed,
        child: Container(
          key: circleKey,
          width: size,
          height: size,
          alignment: Alignment.center,
          decoration: decoration,
          child: AmansiIcon(icon, color: iconColor, size: iconSize),
        ),
      ),
    );
  }
}
