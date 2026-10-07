import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import '../adaptive/amansi_list_tile.dart';
import '../icons/amansi_icons.dart';
import '../icons/amansi_icon.dart';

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
    return AmansiListTile(
      title: Text(title ?? label ?? ''),
      subtitle: status != null ? Text(status!) : null,
      trailing: imageBytes != null ? Image.memory(imageBytes!, width: 40) : const AmansiIcon(AmansiIcons.upload),
      onTap: onTap,
    );
  }
}
