import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../../application/item_selection.dart';
import '../../data/option_dto.dart';
import '../../data/option_group_dto.dart';
import 'size_segment_label.dart';

class ItemSizeQuantityBar extends StatelessWidget {
  const ItemSizeQuantityBar({
    super.key,
    this.sizeGroup,
    required this.selection,
    required this.onSizeSelected,
    required this.onIncrement,
    required this.onDecrement,
    required this.localeName,
  });

  final OptionGroupDto? sizeGroup;
  final ItemSelection selection;
  final void Function(OptionDto option)? onSizeSelected;
  final VoidCallback? onIncrement;
  final VoidCallback? onDecrement;
  final String localeName;

  String? _selectedId(OptionGroupDto group) {
    for (final option in group.options) {
      if (selection.isSelected(option.id)) return option.id;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final group = sizeGroup;
    final stepper = AmansiQuantityStepper(
      compact: true,
      quantity: selection.quantity,
      onIncrement: onIncrement,
      onDecrement: onDecrement,
    );

    if (group == null) {
      return Align(alignment: Alignment.centerRight, child: stepper);
    }

    return Container(
      padding: const EdgeInsets.all(AmansiSpacing.s),
      decoration: BoxDecoration(color: AmansiColors.surfaceMuted, borderRadius: BorderRadius.circular(999)),
      child: Row(
        children: [
          Expanded(child: _buildSegmented(context, group)),
          const SizedBox(width: AmansiSpacing.s),
          stepper,
        ],
      ),
    );
  }

  Widget _buildSegmented(BuildContext context, OptionGroupDto group) {
    final selectedId = _selectedId(group);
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
          ButtonSegment(value: option.id, label: SizeSegmentLabel(option: option, localeName: localeName)),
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
