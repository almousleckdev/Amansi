import 'package:flutter/widgets.dart';

import '../cards/amansi_detail_row.dart';
import '../icons/amansi_icon.dart';
import '../icons/amansi_icon_data.dart';
import '../icons/amansi_icons.dart';
import '../tokens/amansi_colors.dart';
import 'amansi_choice_sheet.dart';
import 'amansi_list_picker.dart';

class AmansiPickerRow<T> extends StatelessWidget {
  const AmansiPickerRow({
    super.key,
    required this.icon,
    required this.label,
    required this.choices,
    required this.selected,
    required this.emptyLabel,
    required this.doneLabel,
    required this.onChosen,
    this.valueLabel,
  });

  final AmansiIconData icon;
  final String label;
  final List<AmansiChoice<T>> choices;
  final T? selected;
  final String emptyLabel;
  final String doneLabel;
  final ValueChanged<T> onChosen;
  final String? valueLabel;

  String? get _value =>
      valueLabel ?? choices.where((choice) => choice.value == selected).map((choice) => choice.label).firstOrNull;

  Future<void> _choose(BuildContext context) async {
    final chosen = await showAmansiListPicker<T>(
      context: context,
      title: label,
      choices: choices,
      selected: selected,
      doneLabel: doneLabel,
    );
    if (chosen != null && context.mounted) onChosen(chosen);
  }

  @override
  Widget build(BuildContext context) {
    final value = choices.isEmpty ? null : _value;
    return AmansiDetailRow(
      icon: icon,
      label: label,
      value: value ?? emptyLabel,
      valueColor: value == null ? AmansiColors.textMuted : AmansiColors.textPrimary,
      trailing: choices.isEmpty
          ? null
          : const AmansiIcon(AmansiIcons.chevronDown, size: 20, color: AmansiColors.textMuted),
      onTap: choices.isEmpty ? null : () => _choose(context),
    );
  }
}
