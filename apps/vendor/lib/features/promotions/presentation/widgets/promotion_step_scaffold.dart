import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

import '../../../../core/widgets/action_button.dart';
import '../../../../core/widgets/bottom_action_bar.dart';
import '../../../../core/widgets/step_bar.dart';

class PromotionStepScaffold extends StatelessWidget {
  const PromotionStepScaffold({
    super.key,
    required this.step,
    required this.title,
    required this.actionLabel,
    required this.onAction,
    required this.children,
    this.header,
    this.busy = false,
  });

  static const _steps = 3;

  final int step;
  final String title;
  final String actionLabel;
  final VoidCallback? onAction;
  final List<Widget> children;
  final Widget? header;
  final bool busy;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AmansiColors.surfaceMuted,
    appBar: AmansiAppBar(title: title),
    body: Column(
      children: [
        StepBar(step: step, steps: _steps),
        ?header,
        Expanded(
          child: AbsorbPointer(
            absorbing: busy,
            child: ListView(padding: const EdgeInsets.all(AmansiSpacing.m), children: children),
          ),
        ),
      ],
    ),
    bottomNavigationBar: BottomActionBar(
      child: ActionButton(label: actionLabel, loading: busy, onPressed: onAction),
    ),
  );
}
