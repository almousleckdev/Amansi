import 'package:flutter/widgets.dart';

import '../tokens/amansi_colors.dart';
import '../tokens/amansi_spacing.dart';
import 'amansi_day_strip_entry.dart';
import 'amansi_tappable.dart';

class AmansiDayStrip extends StatelessWidget {
  const AmansiDayStrip({super.key, required this.entries, required this.selectedIndex, required this.onSelected});

  static const _dayWidth = 48.0;
  static const _dotSize = 6.0;

  static Key dayKey(int index) => ValueKey('amansi_day_strip_$index');
  static Key markKey(int index) => ValueKey('amansi_day_strip_mark_$index');

  final List<AmansiDayStripEntry> entries;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  Widget _day(int index) {
    final entry = entries[index];
    final selected = index == selectedIndex;
    return Semantics(
      key: dayKey(index),
      button: true,
      selected: selected,
      label: entry.semanticLabel,
      excludeSemantics: true,
      onTap: () => onSelected(index),
      child: AmansiTappable(
        onTap: () => onSelected(index),
        child: Container(
          constraints: const BoxConstraints(minWidth: _dayWidth),
          padding: const EdgeInsets.symmetric(horizontal: AmansiSpacing.xs, vertical: AmansiSpacing.s),
          decoration: BoxDecoration(
            color: selected ? AmansiColors.accent : AmansiColors.surface,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(entry.weekday, style: const TextStyle(fontSize: 12, color: AmansiColors.textPrimary)),
              Text(
                entry.day,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AmansiColors.textPrimary),
              ),
              const SizedBox(height: 2),
              Container(
                key: entry.marked ? markKey(index) : null,
                width: _dotSize,
                height: _dotSize,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: entry.marked ? AmansiColors.primary : const Color(0x00000000),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    color: AmansiColors.surface,
    child: SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: AmansiSpacing.m, vertical: AmansiSpacing.xs),
      child: Row(children: [for (var index = 0; index < entries.length; index++) _day(index)]),
    ),
  );
}
