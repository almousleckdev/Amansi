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
  });

  static const incrementKey = Key('amansi_quantity_stepper_increment');
  static const decrementKey = Key('amansi_quantity_stepper_decrement');

  final int quantity;
  final VoidCallback? onIncrement;
  final VoidCallback? onDecrement;

  @override
  Widget build(BuildContext context) {
    final cupertino = isCupertinoPlatform(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _StepButton(
          buttonKey: decrementKey,
          cupertino: cupertino,
          cupertinoIcon: CupertinoIcons.minus_circle,
          materialIcon: Icons.remove_circle_outline,
          onPressed: onDecrement,
        ),
        SizedBox(
          width: AmansiSpacing.xl,
          child: Text(
            '$quantity',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
        ),
        _StepButton(
          buttonKey: incrementKey,
          cupertino: cupertino,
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
    required this.cupertinoIcon,
    required this.materialIcon,
    required this.onPressed,
  });

  final Key buttonKey;
  final bool cupertino;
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
        minimumSize: const Size.square(36),
        onPressed: onPressed,
        child: Icon(cupertinoIcon, color: color, size: 28),
      );
    }
    return IconButton(
      key: buttonKey,
      icon: Icon(materialIcon, color: color, size: 28),
      onPressed: onPressed,
    );
  }
}
