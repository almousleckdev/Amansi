import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import '../../data/category_dto.dart';

class SubcategoryChips extends StatelessWidget {
  const SubcategoryChips({
    super.key,
    required this.allLabel,
    required this.subcategories,
    required this.selectedId,
    required this.onSelected,
  });

  final String allLabel;
  final List<CategoryDto> subcategories;
  final String? selectedId;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) {
    final chips = <(String, String?)>[(allLabel, null), for (final item in subcategories) (item.name, item.id)];
    return SizedBox(
      height: 38,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AmansiSpacing.m),
        itemCount: chips.length,
        separatorBuilder: (_, _) => const SizedBox(width: AmansiSpacing.s),
        itemBuilder: (_, index) {
          final (label, id) = chips[index];
          return AmansiFilterChip(label: label, selected: id == selectedId, onTap: () => onSelected(id));
        },
      ),
    );
  }
}
