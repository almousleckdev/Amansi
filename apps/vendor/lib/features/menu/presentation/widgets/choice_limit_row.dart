import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

class ChoiceLimitRow extends StatelessWidget {
  const ChoiceLimitRow({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    required this.canLower,
    required this.canRaise,
  });

  final String label;
  final int value;
  final ValueChanged<int> onChanged;
  final bool canLower;
  final bool canRaise;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(child: Text(label, style: const TextStyle(fontSize: 14))),
      AmansiQuantityStepper(
        quantity: value,
        onDecrement: canLower ? () => onChanged(value - 1) : null,
        onIncrement: canRaise ? () => onChanged(value + 1) : null,
      ),
    ],
  );
}
