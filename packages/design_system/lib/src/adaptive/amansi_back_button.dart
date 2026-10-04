import 'package:flutter/material.dart';
import '../icons/amansi_icons.dart';
import '../tokens/amansi_colors.dart';
import 'amansi_circle_button.dart';
import 'amansi_icon_button.dart';

class AmansiBackButton extends StatelessWidget {
  const AmansiBackButton({super.key, this.onPressed, this.backgroundColor, this.iconColor = AmansiColors.primary});

  static const circleKey = Key('amansi_back_button_circle');
  static const _iconSize = 32.0;

  final VoidCallback? onPressed;
  final Color? backgroundColor;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    final handlePressed = onPressed ?? () => Navigator.of(context).maybePop();
    final background = backgroundColor;
    if (background == null) {
      return AmansiIconButton(icon: AmansiIcons.back, color: iconColor, size: _iconSize, onPressed: handlePressed);
    }
    return AmansiCircleButton(
      circleKey: circleKey,
      icon: AmansiIcons.back,
      backgroundColor: background,
      iconColor: iconColor,
      iconSize: _iconSize,
      onPressed: handlePressed,
    );
  }
}
