import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'amansi_platform.dart';

Future<T?> showAmansiModalSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  Color? backgroundColor,
  double topRadius = 16,
}) {
  if (isCupertinoPlatform(context)) {
    return showCupertinoModalPopup<T>(
      context: context,
      builder: (popupContext) =>
          _CupertinoSheet(backgroundColor: backgroundColor, child: builder(popupContext)),
    );
  }
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: backgroundColor,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(topRadius)),
    ),
    builder: builder,
  );
}

class _CupertinoSheet extends StatelessWidget {
  const _CupertinoSheet({required this.child, this.backgroundColor});

  final Widget child;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.sizeOf(context).height * 0.9;
    return CupertinoPopupSurface(
      child: ConstrainedBox(
        constraints: BoxConstraints(minWidth: double.infinity, maxHeight: maxHeight),
        child: DefaultTextStyle(
          style: CupertinoTheme.of(context).textTheme.textStyle,
          child: ColoredBox(
            color: backgroundColor ?? const Color(0x00000000),
            child: SafeArea(top: false, child: child),
          ),
        ),
      ),
    );
  }
}
