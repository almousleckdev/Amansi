import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

class MenuRailHeaderDelegate extends SliverPersistentHeaderDelegate {
  const MenuRailHeaderDelegate({required this.topInset, required this.railHeight, required this.rail});

  final double topInset;
  final double railHeight;
  final Widget rail;

  @override
  double get maxExtent => topInset + railHeight;

  @override
  double get minExtent => topInset + railHeight;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return ColoredBox(
      color: AmansiColors.surface,
      child: Padding(
        padding: EdgeInsets.only(top: topInset),
        child: rail,
      ),
    );
  }

  @override
  bool shouldRebuild(MenuRailHeaderDelegate oldDelegate) => true;
}
