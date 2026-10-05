import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

class AmountChip extends StatelessWidget {
  const AmountChip({super.key, required this.label, required this.selected, required this.onPressed});

  static const _height = 48.0;

  final String label;
  final bool selected;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    return Semantics(
      button: true,
      selected: selected,
      enabled: enabled,
      label: label,
      excludeSemantics: true,
      child: AmansiTappable(
        onTap: onPressed,
        child: Container(
          height: _height,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? AmansiColors.primary : AmansiColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: selected ? AmansiColors.primary : AmansiColors.shimmerBase),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: selected ? AmansiColors.surface : (enabled ? AmansiColors.textPrimary : AmansiColors.textMuted),
            ),
          ),
        ),
      ),
    );
  }
}
