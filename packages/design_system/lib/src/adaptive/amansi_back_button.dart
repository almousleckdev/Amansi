import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../tokens/amansi_colors.dart';
import 'amansi_platform.dart';

class AmansiBackButton extends StatelessWidget {
  const AmansiBackButton({super.key, this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final isIOS = isCupertinoPlatform(context);
    final handlePressed = onPressed ?? () => Navigator.of(context).maybePop();

    if (isIOS) {
      return CupertinoButton(
        padding: EdgeInsets.zero,
        onPressed: handlePressed,
        child: const Icon(CupertinoIcons.back, color: AmansiColors.primary, size: 28),
      );
    }
    return IconButton(
      icon: const Icon(Icons.arrow_back, color: AmansiColors.primary),
      onPressed: handlePressed,
    );
  }
}
