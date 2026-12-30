import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'amansi_modal_sheet.dart';
import 'amansi_platform.dart';
import 'cupertino_date_sheet.dart';

Future<TimeOfDay?> showAmansiTimePicker({
  required BuildContext context,
  required TimeOfDay initialTime,
  required String doneLabel,
}) async {
  if (!isCupertinoPlatform(context)) {
    return showTimePicker(
      context: context,
      initialTime: initialTime,
      builder: (context, child) =>
          MediaQuery(data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true), child: child!),
    );
  }
  final chosen = await showAmansiModalSheet<DateTime>(
    context: context,
    builder: (_) => CupertinoDateSheet(
      mode: CupertinoDatePickerMode.time,
      initialDate: DateTime(2000, 1, 1, initialTime.hour, initialTime.minute),
      doneLabel: doneLabel,
    ),
  );
  return chosen == null ? null : TimeOfDay.fromDateTime(chosen);
}
