import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../tokens/amansi_colors.dart';
import 'amansi_platform.dart';

class AmansiBackButton extends StatelessWidget {
  const AmansiBackButton({super.key, this.onPressed, this.backgroundColor});

  static const circleKey = Key('amansi_back_button_circle');

  final VoidCallback? onPressed;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final handlePressed = onPressed ?? () => Navigator.of(context).maybePop();
    final button = isCupertinoPlatform(context)
        ? CupertinoButton(
            padding: EdgeInsets.zero,
            onPressed: handlePressed,
            child: const Icon(CupertinoIcons.back, color: AmansiColors.primary, size: 28),
          )
        : IconButton(
            icon: const Icon(Icons.arrow_back, color: AmansiColors.primary),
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
