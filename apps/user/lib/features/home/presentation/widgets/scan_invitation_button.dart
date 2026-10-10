import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

class ScanInvitationButton extends StatelessWidget {
  const ScanInvitationButton({super.key, required this.onPressed, required this.tooltip});

  static const buttonKey = Key('home_scan_invitation');

  final VoidCallback onPressed;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    return AmansiCircleButton(
      circleKey: buttonKey,
      icon: AmansiIcons.add,
      diameter: 36,
      iconSize: 20,
      tooltip: tooltip,
      backgroundColor: Colors.white.withValues(alpha: 0.18),
      onPressed: onPressed,
    );
  }
}
