import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

class StepBar extends StatelessWidget {
  const StepBar({super.key, required this.step, required this.steps});

  static const _height = 4.0;

  final int step;
  final int steps;

  @override
  Widget build(BuildContext context) => Semantics(
    value: '$step / $steps',
    child: Container(
      color: AmansiColors.surface,
      padding: const EdgeInsets.fromLTRB(AmansiSpacing.m, 0, AmansiSpacing.m, AmansiSpacing.s),
      child: Row(
        spacing: AmansiSpacing.s,
        children: [
          for (var index = 1; index <= steps; index++)
            Expanded(
              child: Container(
                height: _height,
                decoration: BoxDecoration(
                  color: index <= step ? AmansiColors.primary : AmansiColors.shimmerBase,
                  borderRadius: BorderRadius.circular(_height / 2),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}
