import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import '../../../../l10n/generated/app_localizations.dart';
import 'address_label.dart';

class AddressLabelPicker extends StatelessWidget {
  const AddressLabelPicker({super.key, required this.selected, required this.onSelected});

  final AddressLabel selected;
  final ValueChanged<AddressLabel> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final labels = {
      AddressLabel.home: l10n.labelHome,
      AddressLabel.office: l10n.labelOffice,
      AddressLabel.custom: l10n.labelCustom,
    };
    return Wrap(
      spacing: AmansiSpacing.s,
      runSpacing: AmansiSpacing.s,
      children: [
        for (final entry in labels.entries)
          AmansiChip(label: entry.value, selected: selected == entry.key, onPressed: () => onSelected(entry.key)),
      ],
    );
  }
}
