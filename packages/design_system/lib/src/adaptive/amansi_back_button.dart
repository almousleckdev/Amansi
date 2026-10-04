import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../tokens/amansi_colors.dart';
import 'amansi_platform.dart';

class AmansiBackButton extends StatelessWidget {
  const AmansiBackButton({super.key, this.onPressed, this.backgroundColor, this.iconColor = AmansiColors.primary});

  static const circleKey = Key('amansi_back_button_circle');

  final VoidCallback? onPressed;
  final Color? backgroundColor;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    final handlePressed = onPressed ?? () => Navigator.of(context).maybePop();
    final button = isCupertinoPlatform(context)
        ? CupertinoButton(
            padding: EdgeInsets.zero,
            onPressed: handlePressed,
            child: Icon(CupertinoIcons.back, color: iconColor, size: 28),
          )
        : IconButton(
            icon: Icon(Icons.arrow_back, color: iconColor),
            onPressed: handlePressed,
          );
    if (backgroundColor == null) return button;
    return DecoratedBox(
      key: circleKey,
      decoration: BoxDecoration(shape: BoxShape.circle, color: backgroundColor),
      child: button,
    );
  }
}
