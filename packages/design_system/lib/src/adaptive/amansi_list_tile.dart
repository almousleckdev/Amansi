import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'amansi_platform.dart';

class AmansiListTile extends StatelessWidget {
  const AmansiListTile({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
  });

  final Widget title;
  final Widget? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    if (isCupertinoPlatform(context)) {
      return CupertinoListTile(
        title: title,
        subtitle: subtitle,
        leading: leading,
        trailing: trailing,
        onTap: onTap,
      );
    }
    return Material(
      type: MaterialType.transparency,
      child: ListTile(title: title, subtitle: subtitle, leading: leading, trailing: trailing, onTap: onTap),
    );
  }
}
