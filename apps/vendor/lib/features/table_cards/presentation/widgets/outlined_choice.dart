import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

class OutlinedChoice extends StatelessWidget {
  const OutlinedChoice({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    required this.child,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    label: label,
    excludeSemantics: true,
    onTap: onTap,
    child: AmansiTappable(
      onTap: onTap,
      child: Container(
        alignment: Alignment.center,
        padding: const EdgeInsets.all(AmansiSpacing.xs),
        decoration: BoxDecoration(
          color: AmansiColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: selected ? AmansiColors.primary : AmansiColors.shimmerBase, width: 2),
        ),
        child: child,
      ),
    ),
  );
}
