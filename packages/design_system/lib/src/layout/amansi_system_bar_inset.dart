import 'package:flutter/material.dart';

import '../tokens/amansi_colors.dart';

class AmansiSystemBarInset extends StatelessWidget {
  const AmansiSystemBarInset({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Theme.of(context).platform == TargetPlatform.android
      ? ColoredBox(
          color: AmansiColors.surface,
          child: SafeArea(top: false, left: false, right: false, child: child),
        )
      : child;
}
