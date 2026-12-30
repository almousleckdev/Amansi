import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:flutter/widgets.dart';

import '../network/api_error_localizer.dart';

Future<bool> askInSheet(
  BuildContext context, {
  required String title,
  required String hintText,
  required int maxLength,
  required String submitLabel,
  required String doneMessage,
  required Future<void> Function(String text) send,
  String Function(BuildContext context, ApiException failure) describe = localizeApiError,
  String? message,
  List<String> reasons = const [],
  String? otherReason,
  String? dismissLabel,
  String initialText = '',
  Color submitColor = AmansiColors.danger,
}) async {
  final sent = await showAmansiModalSheet<bool>(
    context: context,
    backgroundColor: AmansiColors.surface,
    builder: (sheetContext) => AmansiReasonSheet(
      title: title,
      message: message,
      reasons: reasons,
      otherReason: otherReason,
      hintText: hintText,
      maxLength: maxLength,
      initialText: initialText,
      submitColor: submitColor,
      submitLabel: submitLabel,
      dismissLabel: dismissLabel,
      onDismiss: () => Navigator.of(sheetContext).pop(false),
      onSubmit: (text) async {
        try {
          await send(text);
          if (sheetContext.mounted) Navigator.of(sheetContext).pop(true);
          return null;
        } on ApiException catch (failure) {
          return sheetContext.mounted ? describe(sheetContext, failure) : null;
        }
      },
    ),
  );
  if (sent != true) return false;
  if (context.mounted) showAmansiMessage(context, doneMessage, tone: AmansiMessageTone.success);
  return true;
}
