import 'package:flutter/material.dart';
import 'dart:typed_data';

class AmansiDocumentUploadTile extends StatelessWidget {
  const AmansiDocumentUploadTile({
    super.key,
    this.title,
    this.status,
    this.label,
    this.imageBytes,
    this.onTap,
  });

  final String? title;
  final String? status;
  final String? label;
  final Uint8List? imageBytes;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(title ?? label ?? ''),
      subtitle: status != null ? Text(status!) : null,
      trailing: imageBytes != null ? Image.memory(imageBytes!, width: 40) : const Icon(Icons.upload),
      onTap: onTap,
    );
  }
}
