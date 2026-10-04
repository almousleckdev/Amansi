import 'package:flutter/material.dart';
import '../icons/amansi_icons.dart';
import '../tokens/amansi_colors.dart';
import 'amansi_icon_button.dart';

class AmansiBackButton extends StatelessWidget {
  const AmansiBackButton({
    super.key,
    this.onPressed,
    this.backgroundColor,
    this.iconColor = AmansiColors.primary,
  });

  static const circleKey = Key('amansi_back_button_circle');

  final VoidCallback? onPressed;
  final Color? backgroundColor;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    final button = AmansiIconButton(
      icon: AmansiIcons.back,
      color: iconColor,
      size: 26,
      onPressed: onPressed ?? () => Navigator.of(context).maybePop(),
    );
    if (backgroundColor == null) return button;
    return DecoratedBox(
      key: circleKey,
      decoration: BoxDecoration(shape: BoxShape.circle, color: backgroundColor),
      child: button,
    );
  }
}
