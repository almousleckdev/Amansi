import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../tokens/amansi_colors.dart';
import 'amansi_platform.dart';

class AmansiTextButton extends StatelessWidget {
  const AmansiTextButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.color = AmansiColors.primary,
    this.fontSize,
  });

  final String label;
  final VoidCallback? onPressed;
  final Color color;
  final double? fontSize;

  @override
  Widget build(BuildContext context) {
    final text = Text(
      label,
      style: TextStyle(color: onPressed == null ? AmansiColors.textMuted : color, fontSize: fontSize),
    );
    if (isCupertinoPlatform(context)) {
      return CupertinoButton(padding: EdgeInsets.zero, minimumSize: Size.zero, onPressed: onPressed, child: text);
    }
    return TextButton(onPressed: onPressed, child: text);
  }
}
