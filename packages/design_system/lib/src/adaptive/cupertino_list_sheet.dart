import 'package:flutter/cupertino.dart';

import '../tokens/amansi_colors.dart';
import 'amansi_choice_sheet.dart';
import 'cupertino_picker_sheet.dart';

class CupertinoListSheet<T> extends StatefulWidget {
  const CupertinoListSheet({super.key, required this.choices, required this.initialIndex, required this.doneLabel});

  final List<AmansiChoice<T>> choices;
  final int initialIndex;
  final String doneLabel;

  @override
  State<CupertinoListSheet<T>> createState() => _CupertinoListSheetState<T>();
}

class _CupertinoListSheetState<T> extends State<CupertinoListSheet<T>> {
  static const _itemHeight = 40.0;

  late int _index = widget.initialIndex;
  late final _wheel = FixedExtentScrollController(initialItem: widget.initialIndex);

  @override
  void dispose() {
    _wheel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final letters = CupertinoTheme.of(
      context,
    ).textTheme.dateTimePickerTextStyle.copyWith(color: AmansiColors.textPrimary);
    return CupertinoPickerSheet(
      doneLabel: widget.doneLabel,
      onDone: () => Navigator.of(context).pop(widget.choices[_index].value),
      child: CupertinoPicker(
        itemExtent: MediaQuery.textScalerOf(context).scale(_itemHeight),
        scrollController: _wheel,
        onSelectedItemChanged: (index) => _index = index,
        children: [for (final choice in widget.choices) Center(child: Text(choice.label, style: letters))],
      ),
    );
  }
}
