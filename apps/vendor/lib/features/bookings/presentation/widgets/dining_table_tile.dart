import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

class DiningTableTile extends StatelessWidget {
  const DiningTableTile({
    super.key,
    required this.label,
    required this.filled,
    required this.onTap,
    required this.child,
    this.selected = false,
  });

  final String label;
  final bool filled;
  final VoidCallback? onTap;
  final Widget child;
  final bool selected;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    enabled: onTap != null,
    label: label,
    excludeSemantics: true,
    onTap: onTap,
    child: AmansiTappable(
      onTap: onTap,
      child: Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected
              ? AmansiColors.primary
              : filled
              ? AmansiColors.primary.withValues(alpha: 0.1)
              : AmansiColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: filled || selected ? null : Border.all(color: AmansiColors.primarySoft),
        ),
        child: child,
      ),
    ),
  );
}
