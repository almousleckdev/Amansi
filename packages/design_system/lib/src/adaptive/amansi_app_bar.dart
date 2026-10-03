import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../tokens/amansi_colors.dart';
import 'amansi_back_button.dart';
import 'amansi_platform.dart';

class AmansiAppBar extends StatelessWidget implements PreferredSizeWidget {
  const AmansiAppBar({super.key, required this.title});

  final String title;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    if (isCupertinoPlatform(context)) {
      return CupertinoNavigationBar(
        backgroundColor: AmansiColors.surface,
        automaticallyImplyLeading: false,
        leading: Navigator.of(context).canPop() ? const AmansiBackButton() : null,
        middle: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
      );
    }
    return AppBar(
      backgroundColor: AmansiColors.surface,
      surfaceTintColor: Colors.transparent,
      centerTitle: true,
      leading: Navigator.of(context).canPop() ? const AmansiBackButton() : null,
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
    );
  }
}
