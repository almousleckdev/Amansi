import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../tokens/amansi_colors.dart';
import 'amansi_platform.dart';

class AmansiAddButton extends StatelessWidget {
  const AmansiAddButton({
    super.key,
    required this.onPressed,
    this.diameter = 36,
    this.iconSize = 22,
    this.outlined = false,
  });

  static const buttonKey = Key('amansi_add_button');

  final VoidCallback? onPressed;
  final double diameter;
  final double iconSize;
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    final cupertino = isCupertinoPlatform(context);
    final enabledColor = onPressed == null ? AmansiColors.textMuted : AmansiColors.primary;
    final icon = Icon(
      cupertino ? CupertinoIcons.add : Icons.add,
      color: outlined ? enabledColor : AmansiColors.surface,
      size: iconSize,
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: outlined ? AmansiColors.surface : enabledColor,
        border: outlined ? Border.all(color: enabledColor, width: 1.2) : null,
      ),
      child: SizedBox.square(
        dimension: diameter,
        child: cupertino
            ? CupertinoButton(key: buttonKey, padding: EdgeInsets.zero, onPressed: onPressed, child: icon)
            : IconButton(key: buttonKey, padding: EdgeInsets.zero, icon: icon, onPressed: onPressed),
      ),
    );
  }
}
