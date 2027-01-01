import 'package:flutter/widgets.dart';

import '../tokens/amansi_colors.dart';
import '../tokens/amansi_spacing.dart';

class AmansiBottomBar extends StatelessWidget {
  const AmansiBottomBar({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      color: AmansiColors.surface,
      border: Border(top: BorderSide(color: AmansiColors.shimmerBase)),
    ),
    child: SafeArea(
      top: false,
      child: Padding(padding: const EdgeInsets.all(AmansiSpacing.m), child: child),
    ),
  );
}
