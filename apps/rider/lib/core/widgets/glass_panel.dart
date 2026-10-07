import 'dart:ui' show ImageFilter;

import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

class GlassPanel extends StatelessWidget {
  const GlassPanel({super.key, required this.child, this.radius = 16, this.padding = EdgeInsets.zero});

  static const _blur = 14.0;

  final Widget child;
  final double radius;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final shape = BorderRadius.circular(radius);
    return ClipRRect(
      borderRadius: shape,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: _blur, sigmaY: _blur),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: AmansiColors.surface.withValues(alpha: 0.55),
            borderRadius: shape,
            border: Border.all(color: AmansiColors.surface.withValues(alpha: 0.7)),
          ),
          child: child,
        ),
      ),
    );
  }
}
