import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

import '../../l10n/generated/app_localizations.dart';

class RefreshButton extends StatelessWidget {
  const RefreshButton({super.key, required this.onPressed, this.onPrimary = false});

  static const _size = 40.0;
  static const _translucentWhite = Color(0x29FFFFFF);

  final VoidCallback onPressed;
  final bool onPrimary;

  @override
  Widget build(BuildContext context) {
    return AmansiCircleButton(
      icon: AmansiIcons.refresh,
      tooltip: AppLocalizations.of(context).refreshTooltip,
      backgroundColor: onPrimary ? _translucentWhite : AmansiColors.surface,
      iconColor: onPrimary ? AmansiColors.surface : AmansiColors.primary,
      diameter: _size,
      onPressed: onPressed,
    );
  }
}
