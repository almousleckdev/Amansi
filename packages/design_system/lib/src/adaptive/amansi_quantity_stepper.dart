import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../tokens/amansi_colors.dart';
import '../tokens/amansi_spacing.dart';
import 'amansi_platform.dart';

class AmansiQuantityStepper extends StatelessWidget {
  const AmansiQuantityStepper({
    super.key,
    required this.quantity,
    required this.onIncrement,
    required this.onDecrement,
    this.compact = false,
  });

  static const incrementKey = Key('amansi_quantity_stepper_increment');
  static const decrementKey = Key('amansi_quantity_stepper_decrement');

  final int quantity;
  final VoidCallback? onIncrement;
  final VoidCallback? onDecrement;
  final bool compact;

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
          cupertinoIcon: CupertinoIcons.minus_circle,
          materialIcon: Icons.remove_circle_outline,
          onPressed: onDecrement,
        ),
        SizedBox(
          width: compact ? AmansiSpacing.l : AmansiSpacing.xl,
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
          cupertinoIcon: CupertinoIcons.add_circled,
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
    required this.cupertinoIcon,
    required this.materialIcon,
    required this.onPressed,
  });

  final Key buttonKey;
  final bool cupertino;
  final bool compact;
  final IconData cupertinoIcon;
  final IconData materialIcon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final color = onPressed == null ? AmansiColors.textMuted : AmansiColors.primary;
    if (cupertino) {
      return CupertinoButton(
        key: buttonKey,
        padding: EdgeInsets.zero,
        minimumSize: Size.square(compact ? 30 : 36),
        onPressed: onPressed,
        child: Icon(cupertinoIcon, color: color, size: compact ? 22 : 28),
      );
    }
    return IconButton(
      key: buttonKey,
      icon: Icon(materialIcon, color: color, size: compact ? 22 : 28),
      visualDensity: compact ? VisualDensity.compact : null,
      constraints: compact ? const BoxConstraints.tightFor(width: 34, height: 34) : null,
      padding: compact ? EdgeInsets.zero : const EdgeInsets.all(8),
      onPressed: onPressed,
    );
  }
}
