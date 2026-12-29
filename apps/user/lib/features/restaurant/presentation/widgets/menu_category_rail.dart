import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'menu_category_rail_item.dart';
import 'menu_section.dart';

class MenuCategoryRail extends StatelessWidget {
  const MenuCategoryRail({
    super.key,
    required this.sections,
    required this.selectedId,
    required this.itemKeys,
    required this.controller,
    required this.onSelected,
    this.quantitiesInCart = const {},
  });

  static const width = 80.0;

  final List<MenuSection> sections;
  final String? selectedId;
  final Map<String, GlobalKey> itemKeys;
  final ScrollController controller;
  final ValueChanged<String> onSelected;
  final Map<String, int> quantitiesInCart;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AmansiColors.surfaceMuted,
      child: SizedBox.expand(
        child: SingleChildScrollView(
          controller: controller,
          child: Column(
            children: [
              for (final section in sections)
                MenuCategoryRailItem(
                  key: itemKeys[section.id],
                  label: section.title,
                  selected: section.id == selectedId,
                  countInCart: section.countIn(quantitiesInCart),
                  onTap: () => onSelected(section.id),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
