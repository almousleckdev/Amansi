import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import 'strings/booking_strings.dart';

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
  static const _chosenFromAList = 20;

  final AmansiIconData icon;

  Future<void> _choose(BuildContext context) async {
    final chosen = await showAmansiListPicker<int>(
      context: context,
      title: label,
      choices: [for (var seats = least; seats <= most; seats++) AmansiChoice(value: seats, label: '$seats')],
      selected: count,
      doneLabel: BookingStrings.of(context).doneLabel,
    );
    if (chosen != null && context.mounted) onChanged(chosen);
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AmansiSpacing.s),
    child: Row(
      children: [
        AmansiIconBadge(icon: icon),
        const SizedBox(width: AmansiSpacing.m),
        Expanded(
          child: AmansiTappable(
            onTap: most - least > _chosenFromAList ? () => _choose(context) : null,
            child: Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
          ),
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
