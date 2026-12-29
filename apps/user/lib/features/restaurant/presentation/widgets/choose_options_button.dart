import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import '../../../../l10n/generated/app_localizations.dart';

class ChooseOptionsButton extends StatelessWidget {
  const ChooseOptionsButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: AmansiTappable(
        onTap: onPressed,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: AmansiSpacing.m - 4, vertical: 6),
          decoration: BoxDecoration(color: AmansiColors.accent, borderRadius: BorderRadius.circular(16)),
          child: Text(
            AppLocalizations.of(context).chooseOptionsAction,
            maxLines: 1,
            style: const TextStyle(color: AmansiColors.textPrimary, fontSize: 12, fontWeight: FontWeight.w600),
          ),
        ),
      ),
    );
  }
}
