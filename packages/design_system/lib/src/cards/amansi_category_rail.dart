import 'package:flutter/material.dart';
import '../tokens/amansi_colors.dart';
import 'amansi_category_rail_entry.dart';
import 'amansi_category_rail_item.dart';

class AmansiCategoryRail extends StatelessWidget {
  const AmansiCategoryRail({
    super.key,
    required this.entries,
    required this.selectedId,
    this.itemKeys = const {},
    this.controller,
    required this.onSelected,
  });

  static const width = 80.0;

  final List<AmansiCategoryRailEntry> entries;
  final String? selectedId;
  final Map<String, GlobalKey> itemKeys;
  final ScrollController? controller;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AmansiColors.surfaceMuted,
      child: SizedBox.expand(
        child: SingleChildScrollView(
          controller: controller,
          child: Column(
            children: [
              for (final entry in entries)
                AmansiCategoryRailItem(
                  key: itemKeys[entry.id],
                  label: entry.label,
                  selected: entry.id == selectedId,
                  count: entry.count,
                  onTap: () => onSelected(entry.id),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
