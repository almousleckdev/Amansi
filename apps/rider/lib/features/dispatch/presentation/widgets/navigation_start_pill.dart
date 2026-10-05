import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';

class NavigationStartPill extends StatelessWidget {
  const NavigationStartPill({super.key, required this.onPressed});

  static const _height = 52.0;

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return AmansiTappable(
      onTap: onPressed,
      child: Container(
        height: _height,
        padding: const EdgeInsets.symmetric(horizontal: AmansiSpacing.l),
        decoration: BoxDecoration(
          color: AmansiColors.primary,
          borderRadius: BorderRadius.circular(_height / 2),
          boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 12, offset: Offset(0, 4))],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const AmansiIcon(AmansiIcons.directions, color: AmansiColors.surface, size: 22),
            const SizedBox(width: AmansiSpacing.s),
            Text(
              AppLocalizations.of(context).navigationAction,
              style: const TextStyle(color: AmansiColors.surface, fontSize: 16, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }
}
