import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import '../ordering_status_look.dart';
import 'ordering_status_text.dart';

class OrderingStatusOption extends StatelessWidget {
  const OrderingStatusOption({super.key, required this.look, required this.selected, required this.onTap});

  final OrderingStatusLook look;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    inMutuallyExclusiveGroup: true,
    checked: selected,
    child: AmansiTappable(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(AmansiSpacing.m),
        decoration: BoxDecoration(
          color: AmansiColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: selected ? AmansiColors.primary : AmansiColors.shimmerBase, width: 2),
        ),
        child: Row(
          children: [
            Expanded(child: OrderingStatusText(look: look)),
            if (selected) const AmansiIcon(AmansiIcons.check, color: AmansiColors.primary),
          ],
        ),
      ),
    ),
  );
}
