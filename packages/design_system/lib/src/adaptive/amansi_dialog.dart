import 'package:flutter/material.dart';

import 'amansi_alert_dialog.dart';

Future<bool> showAmansiConfirmationDialog({
  required BuildContext context,
  required String title,
  required String content,
  required String confirmText,
  required String cancelText,
  bool isDestructive = false,
}) async =>
    await showAdaptiveDialog<bool>(
      context: context,
      builder: (dialogContext) => AmansiAlertDialog(
        title: title,
        content: Text(content),
        cancelText: cancelText,
        confirmText: confirmText,
        onCancel: () => Navigator.of(dialogContext).pop(false),
        onConfirm: () => Navigator.of(dialogContext).pop(true),
        isDestructive: isDestructive,
      ),
    ) ??
    false;
