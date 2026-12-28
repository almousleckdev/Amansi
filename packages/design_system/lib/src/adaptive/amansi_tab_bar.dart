import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../tokens/amansi_colors.dart';
import '../tokens/amansi_spacing.dart';
import 'amansi_platform.dart';

class AmansiTabBar extends StatelessWidget {
  const AmansiTabBar({
    super.key,
    required this.labels,
    required this.selectedIndex,
    required this.onChanged,
  });

  static const underlineKey = Key('amansi_tab_bar_underline');

  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    if (isCupertinoPlatform(context)) {
      return CupertinoSlidingSegmentedControl<int>(
        groupValue: selectedIndex,
        onValueChanged: (index) {
          if (index != null) onChanged(index);
        },
        children: {
          for (var i = 0; i < labels.length; i++)
            i: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AmansiSpacing.xs / 2, vertical: AmansiSpacing.xs / 2),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  labels[i],
                  maxLines: 2,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 13),
                ),
              ),
            ),
        },
      );
    }
    return Row(
      children: [
        for (var i = 0; i < labels.length; i++)
          Expanded(
            child: _UnderlinedTab(
              label: labels[i],
              selected: i == selectedIndex,
              onTap: () => onChanged(i),
            ),
          ),
      ],
    );
  }
}

class _UnderlinedTab extends StatelessWidget {
  const _UnderlinedTab({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        key: selected ? AmansiTabBar.underlineKey : null,
        padding: const EdgeInsets.symmetric(vertical: AmansiSpacing.s),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: selected ? AmansiColors.primary : AmansiColors.surfaceMuted,
              width: 2,
            ),
          ),
        ),
        child: Text(
          label,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 13,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            color: selected ? AmansiColors.primary : AmansiColors.textMuted,
          ),
        ),
      ),
    );
  }
}
