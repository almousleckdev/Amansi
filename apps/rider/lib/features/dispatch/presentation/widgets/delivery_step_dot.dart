import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

class DeliveryStepDot extends StatelessWidget {
  const DeliveryStepDot({super.key, required this.icon, required this.reached});

  static const size = 36.0;

  final AmansiIconData icon;
  final bool reached;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: reached ? AmansiColors.primary : AmansiColors.surface,
        border: Border.all(color: reached ? AmansiColors.primary : AmansiColors.shimmerBase, width: 2),
      ),
      child: AmansiIcon(icon, size: 18, color: reached ? AmansiColors.surface : AmansiColors.textMuted),
    );
  }
}
