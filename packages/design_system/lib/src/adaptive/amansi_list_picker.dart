import 'dart:math';

import 'package:flutter/material.dart';

import '../icons/amansi_icon.dart';
import '../icons/amansi_icons.dart';
import '../tokens/amansi_colors.dart';
import 'amansi_choice_sheet.dart';
import 'amansi_modal_sheet.dart';
import 'amansi_platform.dart';
import 'cupertino_list_sheet.dart';

Future<T?> showAmansiListPicker<T>({
  required BuildContext context,
  required String title,
  required List<AmansiChoice<T>> choices,
  required T? selected,
  required String doneLabel,
}) {
  if (isCupertinoPlatform(context)) {
    return showAmansiModalSheet<T>(
      context: context,
      builder: (_) => CupertinoListSheet<T>(
        choices: choices,
        initialIndex: max(0, choices.indexWhere((choice) => choice.value == selected)),
        doneLabel: doneLabel,
      ),
    );
  }
  return showDialog<T>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(title),
      contentPadding: const EdgeInsets.symmetric(vertical: 8),
      content: SizedBox(
        width: double.maxFinite,
        child: ListView(
          shrinkWrap: true,
          children: [
            for (final choice in choices)
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 24),
                title: Text(choice.label),
                selected: choice.value == selected,
                selectedColor: AmansiColors.primary,
                trailing: choice.value == selected
                    ? const AmansiIcon(AmansiIcons.check, color: AmansiColors.primary)
                    : null,
                onTap: () => Navigator.of(dialogContext).pop(choice.value),
              ),
          ],
        ),
      ),
    ),
  );
}
