import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

class SwipeableOrderCard extends StatelessWidget {
  const SwipeableOrderCard({super.key, required this.actions, required this.child});

  static const radius = 18.0;

  final List<AmansiSwipeAction> actions;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        boxShadow: const [BoxShadow(color: Color(0x12000000), blurRadius: 14, offset: Offset(0, 4))],
      ),
      child: AmansiSwipeActionRow(borderRadius: radius, actions: actions, child: child),
    );
  }
}
