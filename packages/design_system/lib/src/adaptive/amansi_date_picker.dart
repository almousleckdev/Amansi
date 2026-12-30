import 'package:flutter/material.dart';
import 'amansi_modal_sheet.dart';
import 'amansi_platform.dart';
import 'cupertino_date_sheet.dart';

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
      builder: (_) =>
          CupertinoDateSheet(initialDate: initialDate, firstDate: firstDate, lastDate: lastDate, doneLabel: doneLabel),
    );
  }
  return showDatePicker(context: context, initialDate: initialDate, firstDate: firstDate, lastDate: lastDate);
}
