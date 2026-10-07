import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import '../../../../l10n/generated/app_localizations.dart';

class EmptyMenuMessage extends StatelessWidget {
  const EmptyMenuMessage({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AmansiSpacing.l),
      child: Center(
        child: Text(
          AppLocalizations.of(context).menuEmptyMessage,
          style: const TextStyle(color: AmansiColors.textMuted),
        ),
      ),
    );
  }
}
