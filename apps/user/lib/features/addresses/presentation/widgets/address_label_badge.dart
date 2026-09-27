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
    final icon = switch (kind) {
      AddressLabel.home => Icons.home_outlined,
      AddressLabel.office => Icons.business_outlined,
      AddressLabel.custom => Icons.place_outlined,
    };
    final displayText = switch (kind) {
      AddressLabel.home => l10n.labelHome,
      AddressLabel.office => l10n.labelOffice,
      AddressLabel.custom => label,
    };
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18),
        const SizedBox(width: 6),
        Text(displayText, style: const TextStyle(fontWeight: FontWeight.w600)),
      ],
    );
  }
}
