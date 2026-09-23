import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

Future<bool> showAmansiConfirmationDialog({
  required BuildContext context,
  required String title,
  required String content,
  required String confirmText,
  required String cancelText,
  bool isDestructive = false,
}) async {
  final platform = Theme.of(context).platform;
  final isIOS = platform == TargetPlatform.iOS || platform == TargetPlatform.macOS;

  final result = await showAdaptiveDialog<bool>(
    context: context,
    builder: (context) {
      if (isIOS) {
        return CupertinoAlertDialog(
          title: Text(title),
          content: Text(content),
          actions: [
            CupertinoDialogAction(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(cancelText),
            ),
            CupertinoDialogAction(
              onPressed: () => Navigator.of(context).pop(true),
              isDestructiveAction: isDestructive,
              child: Text(confirmText),
            ),
          ],
        );
      }

      return AlertDialog(
        title: Text(title),
        content: Text(content),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(cancelText),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: isDestructive ? TextButton.styleFrom(foregroundColor: Colors.red) : null,
            child: Text(confirmText),
          ),
        ],
      );
    },
  );
  return result ?? false;
}
