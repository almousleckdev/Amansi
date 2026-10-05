import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

class OrdersTabs extends StatelessWidget {
  const OrdersTabs({super.key, required this.labels, required this.selectedIndex, required this.onChanged});

  static const _height = 52.0;

  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: _height,
      padding: const EdgeInsets.all(AmansiSpacing.xs),
      decoration: BoxDecoration(color: AmansiColors.surfaceMuted, borderRadius: BorderRadius.circular(_height / 2)),
      child: Row(
        children: [
          for (final (index, label) in labels.indexed)
            Expanded(
              child: Semantics(
                button: true,
                selected: index == selectedIndex,
                label: label,
                excludeSemantics: true,
                child: AmansiTappable(
                  onTap: () => onChanged(index),
                  child: Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: index == selectedIndex ? AmansiColors.primary : Colors.transparent,
                      borderRadius: BorderRadius.circular(_height / 2),
                    ),
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: index == selectedIndex ? AmansiColors.surface : AmansiColors.textMuted,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
