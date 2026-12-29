import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../tokens/amansi_colors.dart';
import '../tokens/amansi_spacing.dart';
import 'amansi_accent_glyph.dart';
import 'amansi_platform.dart';

class AmansiQuantityStepper extends StatelessWidget {
  const AmansiQuantityStepper({
    super.key,
    required this.quantity,
    required this.onIncrement,
    required this.onDecrement,
    this.compact = false,
    this.accent = false,
  });

  static const incrementKey = Key('amansi_quantity_stepper_increment');
  static const decrementKey = Key('amansi_quantity_stepper_decrement');

  static const _accentNumberWidth = 18.0;

  final int quantity;
  final VoidCallback? onIncrement;
  final VoidCallback? onDecrement;
  final bool compact;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    final cupertino = isCupertinoPlatform(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _StepButton(
          buttonKey: decrementKey,
          cupertino: cupertino,
          compact: compact,
          accent: accent,
          accentIcon: Icons.remove,
          materialIcon: Icons.remove_circle_outline,
          onPressed: onDecrement,
        ),
        SizedBox(
          width: accent ? _accentNumberWidth : (compact ? AmansiSpacing.l : AmansiSpacing.xl),
          child: Text(
            '$quantity',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: compact ? 15 : 18, fontWeight: FontWeight.w600),
          ),
        ),
        _StepButton(
          buttonKey: incrementKey,
          cupertino: cupertino,
          compact: compact,
          accent: accent,
          accentFilled: true,
          accentIcon: Icons.add,
          materialIcon: Icons.add_circle_outline,
          onPressed: onIncrement,
        ),
      ],
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({
    required this.buttonKey,
    required this.cupertino,
    required this.compact,
    required this.accent,
    required this.accentIcon,
    required this.materialIcon,
    this.accentFilled = false,
    required this.onPressed,
  });

  static const _accentButtonSize = 28.0;

  final Key buttonKey;
  final bool cupertino;
  final bool compact;
  final bool accent;
  final IconData accentIcon;
  final bool accentFilled;
  final IconData materialIcon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final color = onPressed == null ? AmansiColors.textMuted : AmansiColors.primary;
    final icon = accent
        ? AmansiAccentGlyph(icon: accentIcon, filled: accentFilled, enabled: onPressed != null)
        : Icon(materialIcon, color: color, size: compact ? 22 : 28);
    if (cupertino) {
      return CupertinoButton(
        key: buttonKey,
        padding: EdgeInsets.zero,
        minimumSize: Size.square(accent ? _accentButtonSize : (compact ? 30 : 36)),
        onPressed: onPressed,
        child: icon,
      );
    }
    return IconButton(
      key: buttonKey,
      icon: icon,
      style: accent ? IconButton.styleFrom(tapTargetSize: MaterialTapTargetSize.shrinkWrap) : null,
      visualDensity: compact && !accent ? VisualDensity.compact : null,
      constraints: accent
          ? const BoxConstraints.tightFor(width: _accentButtonSize, height: _accentButtonSize)
          : (compact ? const BoxConstraints.tightFor(width: 34, height: 34) : null),
      padding: compact || accent ? EdgeInsets.zero : const EdgeInsets.all(8),
      onPressed: onPressed,
    );
  }
}
