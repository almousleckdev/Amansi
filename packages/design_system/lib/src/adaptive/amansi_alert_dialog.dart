import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../tokens/amansi_colors.dart';
import '../tokens/amansi_spacing.dart';
import 'amansi_platform.dart';

class AmansiAlertDialog extends StatelessWidget {
  const AmansiAlertDialog({
    super.key,
    required this.title,
    required this.content,
    required this.cancelText,
    required this.confirmText,
    required this.onCancel,
    required this.onConfirm,
    this.isDestructive = false,
  });

  final String title;
  final Widget content;
  final String cancelText;
  final String confirmText;
  final VoidCallback onCancel;
  final VoidCallback? onConfirm;
  final bool isDestructive;

  @override
  Widget build(BuildContext context) {
    if (isCupertinoPlatform(context)) {
      return CupertinoAlertDialog(
        title: Text(title),
        content: Padding(
          padding: const EdgeInsets.only(top: AmansiSpacing.xs),
          child: content,
        ),
        actions: [
          CupertinoDialogAction(onPressed: onCancel, child: Text(cancelText)),
          CupertinoDialogAction(onPressed: onConfirm, isDestructiveAction: isDestructive, child: Text(confirmText)),
        ],
      );
    }
    return AlertDialog(
      title: Text(title),
      content: content,
      actions: [
        TextButton(onPressed: onCancel, child: Text(cancelText)),
        TextButton(
          onPressed: onConfirm,
          style: isDestructive ? TextButton.styleFrom(foregroundColor: AmansiColors.danger) : null,
          child: Text(confirmText),
        ),
      ],
    );
  }
}
