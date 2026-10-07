import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';

class CallPillButton extends StatelessWidget {
  const CallPillButton({super.key, required this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return AmansiTappable(
      onTap: onPressed,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: AmansiSpacing.m, vertical: AmansiSpacing.s),
        decoration: BoxDecoration(
          color: AmansiColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AmansiColors.shimmerBase),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const AmansiIcon(AmansiIcons.phone, size: 18, color: AmansiColors.primary),
            const SizedBox(width: AmansiSpacing.xs),
            Text(
              AppLocalizations.of(context).callAction,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AmansiColors.primary),
            ),
          ],
        ),
      ),
    );
  }
}
