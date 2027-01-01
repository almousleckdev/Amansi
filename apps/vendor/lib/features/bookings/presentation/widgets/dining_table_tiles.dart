import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

class DiningTableTiles extends StatelessWidget {
  const DiningTableTiles({super.key, required this.children, this.tileWidth = 60, this.tileHeight = 48});

  final List<Widget> children;
  final double tileWidth;
  final double tileHeight;

  @override
  Widget build(BuildContext context) => GridView(
    shrinkWrap: true,
    primary: false,
    padding: EdgeInsets.zero,
    gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
      maxCrossAxisExtent: tileWidth,
      mainAxisExtent: MediaQuery.textScalerOf(context).scale(tileHeight),
      mainAxisSpacing: AmansiSpacing.s,
      crossAxisSpacing: AmansiSpacing.s,
    ),
    children: children,
  );
}
