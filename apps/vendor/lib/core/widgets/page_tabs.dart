import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

class PageTabs extends StatelessWidget {
  const PageTabs({
    super.key,
    required this.labels,
    required this.selectedIndex,
    required this.onChanged,
    this.badgeCounts = const {},
  });

  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onChanged;
  final Map<int, int> badgeCounts;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    color: AmansiColors.surface,
    padding: const EdgeInsets.symmetric(horizontal: AmansiSpacing.m, vertical: AmansiSpacing.xs),
    child: AmansiTabBar(
      labels: labels,
      badgeCounts: badgeCounts,
      selectedIndex: selectedIndex,
      selectedColor: AmansiColors.accent,
      onChanged: onChanged,
    ),
  );
}
