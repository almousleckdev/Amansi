import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../tokens/amansi_colors.dart';
import '../tokens/amansi_spacing.dart';
import 'amansi_back_button.dart';
import 'amansi_can_go_back.dart';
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
      titleWidget ?? Text(title ?? '', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600));

  Widget? _leading(BuildContext context) => leading ?? (amansiCanGoBack(context) ? const AmansiBackButton() : null);

  Widget _leadingWithTitle(Widget? resolvedLeading) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      ?resolvedLeading,
      Flexible(child: _titleContent()),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final resolvedLeading = _leading(context);
    if (isCupertinoPlatform(context)) {
      return CupertinoNavigationBar(
        backgroundColor: backgroundColor,
        automaticallyImplyLeading: false,
        transitionBetweenRoutes: false,
        border: null,
        padding: EdgeInsetsDirectional.only(
          start: !centerTitle && resolvedLeading == null ? AmansiSpacing.m : AmansiSpacing.xs,
          end: AmansiSpacing.m,
        ),
        leading: centerTitle ? resolvedLeading : _leadingWithTitle(resolvedLeading),
        middle: centerTitle ? _titleContent() : null,
        trailing: actions.isEmpty ? null : Row(mainAxisSize: MainAxisSize.min, children: actions),
      );
    }
    return AppBar(
      backgroundColor: backgroundColor,
      foregroundColor: foregroundColor,
      surfaceTintColor: Colors.transparent,
      centerTitle: centerTitle,
      titleSpacing: centerTitle ? null : (resolvedLeading == null ? AmansiSpacing.m : 0),
      automaticallyImplyLeading: false,
      leading: resolvedLeading,
      title: _titleContent(),
      actions: actions,
    );
  }
}
