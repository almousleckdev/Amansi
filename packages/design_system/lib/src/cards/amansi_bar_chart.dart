import 'dart:math';

import 'package:flutter/widgets.dart';

import '../tokens/amansi_colors.dart';

class AmansiBarChart extends StatelessWidget {
  const AmansiBarChart({
    super.key,
    required this.values,
    required this.semanticLabel,
    required this.onSelected,
    this.selectedIndex,
  });

  static const height = 120.0;
  static const emptyHeight = 2.0;
  static const _gapShare = 0.15;

  static Key barKey(int index) => ValueKey('amansi_bar_chart_$index');

  final List<num> values;
  final String semanticLabel;
  final ValueChanged<int> onSelected;
  final int? selectedIndex;

  Color _colorOf(int index) {
    if (index == selectedIndex) return AmansiColors.accent;
    return values[index] > 0 ? AmansiColors.primary : AmansiColors.shimmerBase;
  }

  @override
  Widget build(BuildContext context) {
    if (values.isEmpty) return const SizedBox.shrink();
    final highest = values.fold<num>(0, max);
    return Semantics(
      label: semanticLabel,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final slot = constraints.maxWidth / values.length;
          void selectAt(Offset position) => onSelected((position.dx / slot).floor().clamp(0, values.length - 1));
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapUp: (details) => selectAt(details.localPosition),
            onHorizontalDragUpdate: (details) => selectAt(details.localPosition),
            child: SizedBox(
              height: height,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (var index = 0; index < values.length; index++)
                    Expanded(
                      child: Container(
                        key: barKey(index),
                        height: highest > 0 ? max(height * values[index] / highest, emptyHeight) : emptyHeight,
                        margin: EdgeInsets.symmetric(horizontal: slot * _gapShare),
                        decoration: BoxDecoration(
                          color: _colorOf(index),
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(3)),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
