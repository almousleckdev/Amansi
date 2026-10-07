import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../tokens/amansi_spacing.dart';
import 'amansi_modal_sheet.dart';
import 'amansi_platform.dart';

Future<DateTime?> showAmansiDatePicker({
  required BuildContext context,
  required DateTime initialDate,
  required DateTime firstDate,
  required DateTime lastDate,
  required String doneLabel,
}) {
  if (isCupertinoPlatform(context)) {
    return showAmansiModalSheet<DateTime>(
      context: context,
      builder: (_) => _CupertinoDateSheet(
        initialDate: initialDate,
        firstDate: firstDate,
        lastDate: lastDate,
        doneLabel: doneLabel,
      ),
    );
  }
  return showDatePicker(
    context: context,
    initialDate: initialDate,
    firstDate: firstDate,
    lastDate: lastDate,
  );
}

class _CupertinoDateSheet extends StatefulWidget {
  const _CupertinoDateSheet({
    required this.initialDate,
    required this.firstDate,
    required this.lastDate,
    required this.doneLabel,
  });

  final DateTime initialDate;
  final DateTime firstDate;
  final DateTime lastDate;
  final String doneLabel;

  @override
  State<_CupertinoDateSheet> createState() => _CupertinoDateSheetState();
}

class _CupertinoDateSheetState extends State<_CupertinoDateSheet> {
  late DateTime _selected = widget.initialDate;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: CupertinoButton(
            padding: const EdgeInsets.symmetric(horizontal: AmansiSpacing.m),
            onPressed: () => Navigator.of(context).pop(_selected),
            child: Text(widget.doneLabel),
          ),
        ),
        SizedBox(
          height: 216,
          child: CupertinoDatePicker(
            mode: CupertinoDatePickerMode.date,
            initialDateTime: widget.initialDate,
            minimumDate: widget.firstDate,
            maximumDate: widget.lastDate,
            onDateTimeChanged: (value) => _selected = value,
          ),
        ),
      ],
    );
  }
}
