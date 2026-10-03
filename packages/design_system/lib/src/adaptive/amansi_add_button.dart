import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../tokens/amansi_colors.dart';
import 'amansi_platform.dart';

class AmansiAddButton extends StatelessWidget {
  const AmansiAddButton({super.key, required this.onPressed});

  static const buttonKey = Key('amansi_add_button');
  static const _diameter = 36.0;

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final cupertino = isCupertinoPlatform(context);
    final icon = Icon(
      cupertino ? CupertinoIcons.add : Icons.add,
      color: AmansiColors.surface,
      size: 22,
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: onPressed == null ? AmansiColors.textMuted : AmansiColors.primary,
      ),
      child: SizedBox.square(
        dimension: _diameter,
        child: cupertino
            ? CupertinoButton(key: buttonKey, padding: EdgeInsets.zero, onPressed: onPressed, child: icon)
            : IconButton(key: buttonKey, padding: EdgeInsets.zero, icon: icon, onPressed: onPressed),
      ),
    );
  }
}
