import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../tokens/amansi_colors.dart';
import '../tokens/amansi_spacing.dart';
import 'amansi_platform.dart';

class AmansiChip extends StatelessWidget {
  const AmansiChip({super.key, required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    if (isCupertinoPlatform(context)) {
      return CupertinoButton(
        padding: const EdgeInsets.symmetric(horizontal: AmansiSpacing.m, vertical: AmansiSpacing.xs),
        minimumSize: Size.zero,
        color: AmansiColors.surfaceMuted,
        borderRadius: BorderRadius.circular(20),
        onPressed: onPressed,
        child: Text(label, style: const TextStyle(color: AmansiColors.textPrimary, fontSize: 14)),
      );
    }
    return ActionChip(
      label: Text(label),
      backgroundColor: AmansiColors.surfaceMuted,
      side: BorderSide.none,
      onPressed: onPressed,
    );
  }
}
