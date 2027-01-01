import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

class SeatStepperRow extends StatelessWidget {
  const SeatStepperRow({
    super.key,
    required this.label,
    required this.count,
    required this.least,
    required this.most,
    required this.onChanged,
    this.icon = AmansiIcons.table,
  });

  final String label;
  final int count;
  final int least;
  final int most;
  final ValueChanged<int> onChanged;
  final AmansiIconData icon;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AmansiSpacing.s),
    child: Row(
      children: [
        AmansiIconBadge(icon: icon),
        const SizedBox(width: AmansiSpacing.m),
        Expanded(
          child: Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
        ),
        AmansiQuantityStepper(
          compact: true,
          quantity: count,
          onDecrement: count > least ? () => onChanged(count - 1) : null,
          onIncrement: count < most ? () => onChanged(count + 1) : null,
        ),
      ],
    ),
  );
}
