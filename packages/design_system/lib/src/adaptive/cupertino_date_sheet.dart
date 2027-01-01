import 'package:flutter/cupertino.dart';

import 'cupertino_picker_sheet.dart';

class CupertinoDateSheet extends StatefulWidget {
  const CupertinoDateSheet({
    super.key,
    required this.initialDate,
    this.firstDate,
    this.lastDate,
    this.mode = CupertinoDatePickerMode.date,
    required this.doneLabel,
  });

  final DateTime initialDate;
  final DateTime? firstDate;
  final DateTime? lastDate;
  final CupertinoDatePickerMode mode;
  final String doneLabel;

  @override
  State<CupertinoDateSheet> createState() => _CupertinoDateSheetState();
}

class _CupertinoDateSheetState extends State<CupertinoDateSheet> {
  late DateTime _selected = widget.initialDate;

  @override
  Widget build(BuildContext context) => CupertinoPickerSheet(
    doneLabel: widget.doneLabel,
    onDone: () => Navigator.of(context).pop(_selected),
    child: CupertinoDatePicker(
      mode: widget.mode,
      use24hFormat: true,
      initialDateTime: widget.initialDate,
      minimumDate: widget.firstDate,
      maximumDate: widget.lastDate,
      onDateTimeChanged: (value) => _selected = value,
    ),
  );
}
