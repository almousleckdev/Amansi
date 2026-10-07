import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../tokens/amansi_colors.dart';
import '../tokens/amansi_spacing.dart';
import 'amansi_platform.dart';

class AmansiChip extends StatelessWidget {
  const AmansiChip({super.key, required this.label, required this.onPressed, this.selected = false});

  final String label;
  final VoidCallback? onPressed;
  final bool selected;

  bool get _enabled => onPressed != null;

  Color get _background => selected ? AmansiColors.primary : AmansiColors.surfaceMuted;

  Color get _foreground {
    if (!_enabled) return AmansiColors.textMuted;
    return selected ? AmansiColors.surface : AmansiColors.textPrimary;
  }

  @override
  Widget build(BuildContext context) {
    if (isCupertinoPlatform(context)) {
      return CupertinoButton(
        padding: const EdgeInsets.symmetric(horizontal: AmansiSpacing.m, vertical: AmansiSpacing.xs),
        minimumSize: Size.zero,
        color: _background,
        disabledColor: AmansiColors.surfaceMuted,
        borderRadius: BorderRadius.circular(20),
        onPressed: onPressed,
        child: Text(label, style: TextStyle(color: _foreground, fontSize: 14)),
      );
    }
    return ActionChip(
      label: Text(label, style: TextStyle(color: _foreground)),
      backgroundColor: _background,
      disabledColor: AmansiColors.surfaceMuted,
      side: BorderSide.none,
      onPressed: onPressed,
    );
  }
}
