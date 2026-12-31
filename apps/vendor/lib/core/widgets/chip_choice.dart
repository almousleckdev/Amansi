import 'package:amansi_application_form/amansi_application_form.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

class ChipChoice<T> extends StatelessWidget {
  const ChipChoice({
    super.key,
    required this.label,
    required this.choices,
    required this.describe,
    required this.isSelected,
    required this.onSelected,
  });

  final String label;
  final Iterable<T> choices;
  final String Function(T choice) describe;
  final bool Function(T choice) isSelected;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) => ApplicationLabel(
    label: label,
    child: Wrap(
      spacing: AmansiSpacing.s,
      runSpacing: AmansiSpacing.s,
      children: [
        for (final choice in choices)
          AmansiFilterChip(label: describe(choice), selected: isSelected(choice), onTap: () => onSelected(choice)),
      ],
    ),
  );
}
