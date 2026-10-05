import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../tokens/amansi_colors.dart';
import '../tokens/amansi_spacing.dart';
import 'amansi_back_button.dart';
import 'amansi_platform.dart';

class AmansiAppBar extends StatelessWidget implements PreferredSizeWidget {
  const AmansiAppBar({
    super.key,
    this.title,
    this.titleWidget,
    this.leading,
    this.actions = const [],
    this.backgroundColor = AmansiColors.surface,
    this.foregroundColor,
    this.centerTitle = true,
  });

  final String? title;
  final Widget? titleWidget;
  final Widget? leading;
  final List<Widget> actions;
  final Color backgroundColor;
  final Color? foregroundColor;
  final bool centerTitle;

  @override
  Size get preferredSize => const Size.fromHeight(48);

  Widget _titleContent() =>
      titleWidget ?? Text(title ?? '', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700));

  Widget? _leading(BuildContext context) =>
      leading ?? (Navigator.of(context).canPop() ? const AmansiBackButton() : null);

  @override
  Widget build(BuildContext context) {
    final resolvedLeading = _leading(context);
    if (isCupertinoPlatform(context)) {
      return CupertinoNavigationBar(
        backgroundColor: backgroundColor,
        automaticallyImplyLeading: false,
        border: null,
        padding: EdgeInsetsDirectional.only(start: AmansiSpacing.xs, end: AmansiSpacing.m),
        leading: centerTitle ? resolvedLeading : (resolvedLeading ?? _titleContent()),
        middle: centerTitle ? _titleContent() : null,
        trailing: actions.isEmpty ? null : Row(mainAxisSize: MainAxisSize.min, children: actions),
      );
    }
    return AppBar(
      backgroundColor: backgroundColor,
      foregroundColor: foregroundColor,
      surfaceTintColor: Colors.transparent,
      centerTitle: centerTitle,
      titleSpacing: centerTitle ? null : AmansiSpacing.m,
      automaticallyImplyLeading: false,
      leading: resolvedLeading,
      title: _titleContent(),
      actions: actions,
    );
  }
}
