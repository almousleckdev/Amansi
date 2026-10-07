import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

class HomePanelCornerBand extends StatelessWidget {
  const HomePanelCornerBand({super.key, required this.scrollOffset, required this.height});

  final ValueListenable<double> scrollOffset;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: ValueListenableBuilder<double>(
        valueListenable: scrollOffset,
        builder: (_, offset, _) => SizedBox(
          height: (height - offset).clamp(0, height),
          child: const ColoredBox(color: AmansiColors.primarySoft),
        ),
      ),
    );
  }
}
