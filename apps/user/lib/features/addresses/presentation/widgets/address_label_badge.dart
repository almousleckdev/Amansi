import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import '../../../../l10n/generated/app_localizations.dart';

enum AddressLabel { home, office, custom }

AddressLabel addressLabelOf(String label) {
  if (label == 'Home') return AddressLabel.home;
  if (label == 'Office') return AddressLabel.office;
  return AddressLabel.custom;
}

class AddressLabelBadge extends StatelessWidget {
  const AddressLabelBadge({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final kind = addressLabelOf(label);
    final displayText = switch (kind) {
      AddressLabel.home => l10n.labelHome,
      AddressLabel.office => l10n.labelOffice,
      AddressLabel.custom => label,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: AmansiColors.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        displayText,
        style: const TextStyle(
          color: AmansiColors.primary,
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
      ),
    );
  }
}
