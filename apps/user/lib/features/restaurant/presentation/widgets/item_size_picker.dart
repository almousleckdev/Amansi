import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../application/item_selection.dart';
import '../../data/option_dto.dart';
import '../../data/option_group_dto.dart';
import 'size_segment_label.dart';

class ItemSizePicker extends StatelessWidget {
  const ItemSizePicker({
    super.key,
    required this.group,
    required this.selection,
    required this.onSizeSelected,
    required this.localeName,
  });

  final OptionGroupDto group;
  final ItemSelection selection;
  final void Function(OptionDto option)? onSizeSelected;
  final String localeName;

  String? get _selectedId {
    for (final option in group.options) {
      if (selection.isSelected(option.id)) return option.id;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(group.name, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
            ),
            AmansiStatusPill(label: AppLocalizations.of(context).requiredOptionLabel, tone: AmansiStatusTone.neutral),
          ],
        ),
        const SizedBox(height: AmansiSpacing.s),
        SizedBox(width: double.infinity, child: _buildSegmented(context)),
      ],
    );
  }

  Widget _buildSegmented(BuildContext context) {
    final selectedId = _selectedId;
    if (isCupertinoPlatform(context)) {
      return CupertinoSlidingSegmentedControl<String>(
        groupValue: selectedId,
        children: {
          for (final option in group.options) option.id: SizeSegmentLabel(option: option, localeName: localeName),
        },
        onValueChanged: (id) {
          if (id == null) return;
          onSizeSelected?.call(group.options.firstWhere((option) => option.id == id));
        },
      );
    }
    return SegmentedButton<String>(
      segments: [
        for (final option in group.options)
          ButtonSegment(
            value: option.id,
            label: SizeSegmentLabel(option: option, localeName: localeName),
          ),
      ],
      selected: selectedId == null ? const <String>{} : {selectedId},
      emptySelectionAllowed: true,
      showSelectedIcon: false,
      onSelectionChanged: (ids) {
        if (ids.isEmpty) return;
        onSizeSelected?.call(group.options.firstWhere((option) => option.id == ids.first));
      },
    );
  }
}
