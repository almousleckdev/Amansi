import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../tokens/amansi_colors.dart';
import '../tokens/amansi_spacing.dart';
import 'amansi_platform.dart';

const _dialogRadius = 28.0;
const _dialogMargin = 28.0;

Future<void> showAmansiContentDialog({required BuildContext context, required WidgetBuilder builder}) {
  if (isCupertinoPlatform(context)) {
    return showCupertinoDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) => Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: _dialogMargin, vertical: AmansiSpacing.xl),
          child: _DialogSurface(child: builder(dialogContext)),
        ),
      ),
    );
  }
  return showDialog<void>(
    context: context,
    builder: (dialogContext) => Dialog(
      backgroundColor: AmansiColors.surface,
      surfaceTintColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: _dialogMargin, vertical: AmansiSpacing.xl),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(_dialogRadius)),
      clipBehavior: Clip.antiAlias,
      child: builder(dialogContext),
    ),
  );
}

class _DialogSurface extends StatelessWidget {
  const _DialogSurface({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(_dialogRadius),
      child: ColoredBox(
        color: AmansiColors.surface,
        child: DefaultTextStyle(style: CupertinoTheme.of(context).textTheme.textStyle, child: child),
      ),
    );
  }
}
