import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/recipient_gender.dart';
import '../recipient_gender_label.dart';

class RecipientTitlePicker extends StatelessWidget {
  const RecipientTitlePicker({super.key, required this.selected, required this.onSelected});

  final RecipientGender? selected;
  final ValueChanged<RecipientGender?> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Wrap(
      spacing: AmansiSpacing.s,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(l10n.recipientGenderLabel, style: const TextStyle(color: AmansiColors.textMuted, fontSize: 13)),
        for (final gender in RecipientGender.values)
          AmansiChip(
            label: recipientGenderLabel(l10n, gender),
            selected: selected == gender,
            onPressed: () => onSelected(selected == gender ? null : gender),
          ),
      ],
    );
  }
}
