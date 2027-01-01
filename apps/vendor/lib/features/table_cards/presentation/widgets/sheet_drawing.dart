import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

class SheetDrawing extends StatelessWidget {
  const SheetDrawing({super.key, required this.cardsAcross, required this.color});

  static const _width = 30.0;
  static const _height = 42.0;
  static const _gap = 2.0;

  final int cardsAcross;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: _width,
    height: _height,
    padding: const EdgeInsets.all(_gap),
    decoration: BoxDecoration(
      border: Border.all(color: AmansiColors.shimmerBase),
      borderRadius: BorderRadius.circular(3),
    ),
    child: Column(
      spacing: _gap,
      children: [
        for (var row = 0; row < cardsAcross; row++)
          Expanded(
            child: Row(
              spacing: _gap,
              children: [
                for (var column = 0; column < cardsAcross; column++)
                  Expanded(
                    child: DecoratedBox(
                      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2)),
                      child: const SizedBox.expand(),
                    ),
                  ),
              ],
            ),
          ),
      ],
    ),
  );
}
