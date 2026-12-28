import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

class CallRoundButton extends StatelessWidget {
  const CallRoundButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.color = Colors.white24,
    this.iconColor = Colors.white,
    this.selected,
  });

  static const _diameter = 68.0;
  static const _width = 104.0;

  final AmansiIconData icon;
  final String label;
  final VoidCallback onPressed;
  final Color color;
  final Color iconColor;
  final bool? selected;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    toggled: selected,
    label: label,
    excludeSemantics: true,
    onTap: onPressed,
    child: AmansiTappable(
      onTap: onPressed,
      child: SizedBox(
        width: _width,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: _diameter,
              height: _diameter,
              alignment: Alignment.center,
              decoration: BoxDecoration(shape: BoxShape.circle, color: color),
              child: AmansiIcon(icon, color: iconColor, size: 30),
            ),
            const SizedBox(height: AmansiSpacing.s),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white, fontSize: 13),
            ),
          ],
        ),
      ),
    ),
  );
}
