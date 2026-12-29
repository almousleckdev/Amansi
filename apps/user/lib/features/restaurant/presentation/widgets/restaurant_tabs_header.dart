import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

class RestaurantTabsHeader extends StatelessWidget {
  const RestaurantTabsHeader({super.key, required this.labels, required this.selectedIndex, required this.onChanged});

  static const _padding = 24.0;
  static const _twoLines = 32.0;

  static double heightOf(BuildContext context) => _padding + MediaQuery.textScalerOf(context).scale(_twoLines);

  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: heightOf(context),
      color: AmansiColors.surface,
      padding: const EdgeInsets.symmetric(horizontal: AmansiSpacing.m),
      alignment: Alignment.center,
      child: AmansiTabBar(
        labels: labels,
        selectedIndex: selectedIndex,
        selectedColor: AmansiColors.accent,
        onChanged: onChanged,
      ),
    );
  }
}
