import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../tokens/amansi_colors.dart';
import 'amansi_accent_glyph.dart';
import 'amansi_platform.dart';

class AmansiAddButton extends StatelessWidget {
  const AmansiAddButton({
    super.key,
    required this.onPressed,
    this.diameter = 36,
    this.iconSize = 22,
    this.outlined = false,
    this.accent = false,
  });

  static const buttonKey = Key('amansi_add_button');

  final VoidCallback? onPressed;
  final double diameter;
  final double iconSize;
  final bool outlined;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    final cupertino = isCupertinoPlatform(context);
    final enabledColor = onPressed == null ? AmansiColors.textMuted : AmansiColors.primary;
    final icon = Icon(
      Icons.add,
      color: outlined ? enabledColor : AmansiColors.surface,
      size: iconSize,
    );
    if (accent) {
      final glyph = AmansiAccentGlyph(
        icon: Icons.add,
        filled: !outlined,
        enabled: onPressed != null,
        diameter: diameter,
        iconSize: iconSize,
      );
      return SizedBox.square(dimension: diameter, child: _pressable(cupertino, glyph));
    }
    return DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: outlined ? AmansiColors.surface : enabledColor,
        border: outlined ? Border.all(color: enabledColor, width: 1.2) : null,
      ),
      child: SizedBox.square(
        dimension: diameter,
        child: _pressable(cupertino, icon),
      ),
    );
  }

  Widget _pressable(bool cupertino, Widget child) => cupertino
      ? CupertinoButton(key: buttonKey, padding: EdgeInsets.zero, onPressed: onPressed, child: child)
      : IconButton(key: buttonKey, padding: EdgeInsets.zero, icon: child, onPressed: onPressed);
}
