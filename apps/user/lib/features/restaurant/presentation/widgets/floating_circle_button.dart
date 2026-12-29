import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

class FloatingCircleButton extends StatelessWidget {
  const FloatingCircleButton({super.key, required this.icon, required this.onPressed, this.tooltip});

  final AmansiIconData icon;
  final VoidCallback onPressed;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.12), blurRadius: 12, offset: const Offset(0, 4))],
      ),
      child: AmansiCircleButton(
        icon: icon,
        tooltip: tooltip,
        diameter: 40,
        iconSize: 20,
        backgroundColor: AmansiColors.surface,
        iconColor: AmansiColors.textPrimary,
        onPressed: onPressed,
      ),
    );
  }
}
