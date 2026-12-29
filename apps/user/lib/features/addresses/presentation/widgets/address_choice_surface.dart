import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

class AddressChoiceSurface extends StatelessWidget {
  const AddressChoiceSurface({super.key, required this.inUse, required this.onTap, required this.child});

  final bool inUse;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: inUse,
    child: AmansiTappable(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.fromLTRB(AmansiSpacing.m, AmansiSpacing.s, AmansiSpacing.m, 0),
        padding: const EdgeInsets.fromLTRB(AmansiSpacing.m, AmansiSpacing.m, AmansiSpacing.s, AmansiSpacing.m),
        decoration: BoxDecoration(
          color: inUse ? AmansiColors.primary.withValues(alpha: 0.06) : AmansiColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: inUse ? AmansiColors.primary : AmansiColors.shimmerBase, width: inUse ? 1.5 : 1),
        ),
        child: child,
      ),
    ),
  );
}
