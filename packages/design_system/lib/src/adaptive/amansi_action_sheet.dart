import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

enum DocumentAction { camera, gallery, pdf }

Future<DocumentAction?> showAmansiDocumentActionSheet(BuildContext context) async {
  final platform = Theme.of(context).platform;
  final isIOS = platform == TargetPlatform.iOS || platform == TargetPlatform.macOS;

  if (isIOS) {
    return showCupertinoModalPopup<DocumentAction>(
      context: context,
      builder: (context) => CupertinoActionSheet(
        title: const Text('Select Source'),
        actions: [
          CupertinoActionSheetAction(
            onPressed: () => Navigator.pop(context, DocumentAction.camera),
            child: const Text('Take a Picture'),
          ),
          CupertinoActionSheetAction(
            onPressed: () => Navigator.pop(context, DocumentAction.gallery),
            child: const Text('Choose from Gallery'),
          ),
          CupertinoActionSheetAction(
            onPressed: () => Navigator.pop(context, DocumentAction.pdf),
            child: const Text('Upload PDF File'),
          ),
        ],
        cancelButton: CupertinoActionSheetAction(
          onPressed: () => Navigator.pop(context),
          isDefaultAction: true,
          child: const Text('Cancel'),
        ),
      ),
    );
  }

  return showModalBottomSheet<DocumentAction>(
    context: context,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (BuildContext context) {
      return SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Take a Picture'),
              onTap: () => Navigator.pop(context, DocumentAction.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Choose from Gallery'),
              onTap: () => Navigator.pop(context, DocumentAction.gallery),
            ),
            ListTile(
              leading: const Icon(Icons.insert_drive_file),
              title: const Text('Upload PDF File'),
              onTap: () => Navigator.pop(context, DocumentAction.pdf),
            ),
          ],
        ),
      );
    },
  );
}
