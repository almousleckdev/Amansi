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
  });

  static const width = 84.0;
  static const itemExtent = 44.0;

  final List<MenuSection> sections;
  final String? selectedId;
  final Map<String, GlobalKey> itemKeys;
  final ScrollController controller;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: ColoredBox(
        color: AmansiColors.surface,
        child: ListView(
          controller: controller,
          padding: const EdgeInsets.symmetric(horizontal: AmansiSpacing.xs, vertical: AmansiSpacing.xs),
          children: [
            for (final section in sections)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 1),
                child: MenuCategoryRailItem(
                  key: itemKeys[section.id],
                  label: section.title,
                  selected: section.id == selectedId,
                  onTap: () => onSelected(section.id),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
