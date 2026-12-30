import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

class BottomActionBar extends StatelessWidget {
  const BottomActionBar({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: AmansiColors.surface,
    child: SafeArea(
      top: false,
      child: Padding(padding: const EdgeInsets.all(AmansiSpacing.m), child: child),
    ),
  );
}
