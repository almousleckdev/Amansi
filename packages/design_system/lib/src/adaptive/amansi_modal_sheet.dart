import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'amansi_platform.dart';

Future<T?> showAmansiModalSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
}) {
  if (isCupertinoPlatform(context)) {
    return showCupertinoModalPopup<T>(
      context: context,
      builder: (popupContext) => _CupertinoSheet(child: builder(popupContext)),
    );
  }
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: builder,
  );
}

class _CupertinoSheet extends StatelessWidget {
  const _CupertinoSheet({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.sizeOf(context).height * 0.9;
    return CupertinoPopupSurface(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: DefaultTextStyle(
          style: CupertinoTheme.of(context).textTheme.textStyle,
          child: SafeArea(top: false, child: child),
        ),
      ),
    );
  }
}
