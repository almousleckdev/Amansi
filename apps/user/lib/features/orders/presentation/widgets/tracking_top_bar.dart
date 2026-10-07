import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

class TrackingTopBar extends StatelessWidget {
  const TrackingTopBar({
    super.key,
    required this.onBack,
    required this.onRefresh,
    required this.refreshTooltip,
    this.onCancel,
    this.cancelTooltip,
  });

  static const _diameter = 40.0;

  final VoidCallback onBack;
  final VoidCallback onRefresh;
  final String refreshTooltip;
  final VoidCallback? onCancel;
  final String? cancelTooltip;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        AmansiCircleButton(
          icon: AmansiIcons.back,
          onPressed: onBack,
          backgroundColor: AmansiColors.surface,
          iconColor: AmansiColors.textPrimary,
          iconSize: 22,
          diameter: _diameter,
        ),
        const Spacer(),
        if (onCancel != null) ...[
          AmansiCircleButton(
            icon: AmansiIcons.cancelled,
            onPressed: onCancel,
            tooltip: cancelTooltip,
            backgroundColor: AmansiColors.danger,
            iconColor: AmansiColors.surface,
            iconSize: 20,
            diameter: _diameter,
          ),
          const SizedBox(width: AmansiSpacing.s),
        ],
        AmansiCircleButton(
          icon: AmansiIcons.refresh,
          onPressed: onRefresh,
          tooltip: refreshTooltip,
          backgroundColor: AmansiColors.surface,
          iconColor: AmansiColors.textPrimary,
          iconSize: 20,
          diameter: _diameter,
        ),
      ],
    );
  }
}
