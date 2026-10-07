import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import 'delivery_step_dot.dart';

class DeliveryStepper extends StatelessWidget {
  const DeliveryStepper({super.key, required this.currentStep});

  final int currentStep;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final steps = [
      (AmansiIcons.rider, l10n.stepEnRoute),
      (AmansiIcons.restaurant, l10n.stepPickup),
      (AmansiIcons.deliveries, l10n.stepDelivering),
      (AmansiIcons.done, l10n.stepDone),
    ];
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (index, step) in steps.indexed) ...[
          if (index > 0)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: DeliveryStepDot.size / 2 - 1),
                child: Container(
                  height: 2,
                  color: index <= currentStep ? AmansiColors.primary : AmansiColors.shimmerBase,
                ),
              ),
            ),
          SizedBox(
            width: 64,
            child: Column(
              children: [
                DeliveryStepDot(icon: step.$1, reached: index <= currentStep),
                const SizedBox(height: AmansiSpacing.xs),
                Text(
                  step.$2,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: index == currentStep ? FontWeight.w600 : FontWeight.w500,
                    color: index <= currentStep ? AmansiColors.primary : AmansiColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
