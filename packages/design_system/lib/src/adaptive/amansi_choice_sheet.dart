import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'amansi_platform.dart';

class AmansiChoice<T> {
  const AmansiChoice({required this.value, required this.label});

  final T value;
  final String label;
}

Future<T?> showAmansiChoiceSheet<T>({
  required BuildContext context,
  required String title,
  required String cancelLabel,
  required List<AmansiChoice<T>> choices,
}) {
  if (isCupertinoPlatform(context)) {
    return showCupertinoModalPopup<T>(
      context: context,
      builder: (sheetContext) => CupertinoActionSheet(
        title: Text(title),
        actions: [
          for (final choice in choices)
            CupertinoActionSheetAction(
              onPressed: () => Navigator.pop(sheetContext, choice.value),
              child: Text(choice.label),
            ),
        ],
        cancelButton: CupertinoActionSheetAction(
          onPressed: () => Navigator.pop(sheetContext),
          child: Text(cancelLabel),
        ),
      ),
    );
  }
  return showModalBottomSheet<T>(
    context: context,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
    builder: (sheetContext) => SafeArea(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final choice in choices)
              ListTile(title: Text(choice.label), onTap: () => Navigator.pop(sheetContext, choice.value)),
          ],
        ),
      ),
    ),
  );
}
