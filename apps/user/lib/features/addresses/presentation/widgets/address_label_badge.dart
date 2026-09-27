import 'package:flutter/material.dart';
import '../../../../l10n/generated/app_localizations.dart';

enum AddressLabel { home, office, custom }

AddressLabel addressLabelOf(BuildContext context, String label) {
  final l10n = AppLocalizations.of(context);
  if (label.toLowerCase() == l10n.labelHome.toLowerCase()) return AddressLabel.home;
  if (label.toLowerCase() == l10n.labelOffice.toLowerCase()) return AddressLabel.office;
  return AddressLabel.custom;
}

class AddressLabelBadge extends StatelessWidget {
  const AddressLabelBadge({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final kind = addressLabelOf(context, label);
    final icon = switch (kind) {
      AddressLabel.home => Icons.home_outlined,
      AddressLabel.office => Icons.business_outlined,
      AddressLabel.custom => Icons.place_outlined,
    };
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
      ],
    );
  }
}
