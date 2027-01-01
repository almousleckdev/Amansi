import 'package:amansi_application_form/amansi_application_form.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

class ChipChoice<T> extends StatelessWidget {
  const ChipChoice({
    super.key,
    this.label,
    required this.choices,
    required this.describe,
    required this.isSelected,
    required this.onSelected,
    this.backgroundColor = AmansiColors.surface,
  });

  final String? label;
  final Iterable<T> choices;
  final String Function(T choice) describe;
  final bool Function(T choice) isSelected;
  final ValueChanged<T> onSelected;
  final Color backgroundColor;

  @override
  Widget build(BuildContext context) {
    final chips = Wrap(
      spacing: AmansiSpacing.s,
      runSpacing: AmansiSpacing.s,
      children: [
        for (final choice in choices)
          AmansiFilterChip(
            label: describe(choice),
            selected: isSelected(choice),
            backgroundColor: backgroundColor,
            onTap: () => onSelected(choice),
          ),
      ],
    );
    final label = this.label;
    return label == null ? chips : ApplicationLabel(label: label, child: chips);
  }
}
