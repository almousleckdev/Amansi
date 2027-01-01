import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../tokens/amansi_colors.dart';
import '../tokens/amansi_spacing.dart';
import 'amansi_platform.dart';

class AmansiContentDialogFrame extends StatelessWidget {
  const AmansiContentDialogFrame({super.key, required this.child});

  static const _radius = BorderRadius.all(Radius.circular(28));
  static const _margin = EdgeInsets.symmetric(horizontal: 28, vertical: AmansiSpacing.xl);

  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!isCupertinoPlatform(context)) {
      return Dialog(
        backgroundColor: AmansiColors.surface,
        surfaceTintColor: Colors.transparent,
        insetPadding: _margin,
        shape: const RoundedRectangleBorder(borderRadius: _radius),
        clipBehavior: Clip.antiAlias,
        child: child,
      );
    }
    return Center(
      child: Padding(
        padding: _margin,
        child: ClipRRect(
          borderRadius: _radius,
          child: ColoredBox(
            color: AmansiColors.surface,
            child: DefaultTextStyle(style: CupertinoTheme.of(context).textTheme.textStyle, child: child),
          ),
        ),
      ),
    );
  }
}
