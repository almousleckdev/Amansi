import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../icons/amansi_icon_data.dart';
import '../icons/amansi_icon.dart';
import '../tokens/amansi_colors.dart';
import 'amansi_platform.dart';

class AmansiIconButton extends StatelessWidget {
  const AmansiIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.color = AmansiColors.textPrimary,
    this.size = 24,
    this.tooltip,
  });

  final AmansiIconData icon;
  final VoidCallback? onPressed;
  final Color color;
  final double size;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final glyph = AmansiIcon(icon, color: color, size: size);
    if (isCupertinoPlatform(context)) {
      return Semantics(
        label: tooltip,
        button: true,
        child: CupertinoButton(padding: EdgeInsets.zero, minimumSize: Size.square(size + 12), onPressed: onPressed, child: glyph),
      );
    }
    return IconButton(icon: glyph, tooltip: tooltip, onPressed: onPressed);
  }
}
