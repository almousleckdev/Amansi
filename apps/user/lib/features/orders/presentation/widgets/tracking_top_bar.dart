import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

class TrackingTopBar extends StatelessWidget {
  const TrackingTopBar({super.key, required this.onBack, required this.onRefresh, required this.refreshTooltip});

  static const _diameter = 40.0;

  final VoidCallback onBack;
  final VoidCallback onRefresh;
  final String refreshTooltip;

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
