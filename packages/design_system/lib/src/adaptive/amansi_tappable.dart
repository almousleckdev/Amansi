import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'amansi_platform.dart';

class AmansiTappable extends StatelessWidget {
  const AmansiTappable({super.key, required this.onTap, required this.child});

  final VoidCallback? onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (isCupertinoPlatform(context)) {
      final textStyle = DefaultTextStyle.of(context).style;
      return CupertinoButton(
        padding: EdgeInsets.zero,
        minimumSize: Size.zero,
        onPressed: onTap,
        child: DefaultTextStyle(style: textStyle, child: child),
      );
    }
    return InkWell(onTap: onTap, child: child);
  }
}
