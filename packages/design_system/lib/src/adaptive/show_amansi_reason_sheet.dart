import 'package:flutter/widgets.dart';

import '../tokens/amansi_colors.dart';
import 'amansi_modal_sheet.dart';
import 'amansi_reason_sheet.dart';

Future<String?> showAmansiReasonSheet({
  required BuildContext context,
  required String title,
  required String message,
  required List<String> reasons,
  required String otherReason,
  required String hintText,
  required int maxLength,
  required String submitLabel,
  required String dismissLabel,
}) => showAmansiModalSheet<String>(
  context: context,
  backgroundColor: AmansiColors.surface,
  builder: (sheetContext) => AmansiReasonSheet(
    title: title,
    message: message,
    reasons: reasons,
    otherReason: otherReason,
    hintText: hintText,
    maxLength: maxLength,
    submitLabel: submitLabel,
    dismissLabel: dismissLabel,
    onDismiss: () => Navigator.of(sheetContext).pop(),
    onSubmit: (reason) async {
      Navigator.of(sheetContext).pop(reason);
      return null;
    },
  ),
);
