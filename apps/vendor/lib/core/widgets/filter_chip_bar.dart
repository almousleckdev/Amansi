import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

class FilterChipBar extends StatelessWidget {
  const FilterChipBar({super.key, required this.labels, required this.selectedIndex, required this.onSelected});

  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    color: AmansiColors.surface,
    child: SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: AmansiSpacing.m, vertical: AmansiSpacing.s),
      child: Row(
        spacing: AmansiSpacing.s,
        children: [
          for (final (index, label) in labels.indexed)
            AmansiFilterChip(
              label: label,
              selected: index == selectedIndex,
              backgroundColor: AmansiColors.surfaceMuted,
              onTap: () => onSelected(index),
            ),
        ],
      ),
    ),
  );
}
