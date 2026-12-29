import 'dart:io';

import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'dashed_frame_painter.dart';

class ApplicationDocumentPreview extends StatelessWidget {
  const ApplicationDocumentPreview({
    super.key,
    required this.icon,
    required this.url,
    required this.pickedPath,
    required this.uploading,
  });

  static const _size = 64.0;
  static const _radius = 10.0;

  final AmansiIconData icon;
  final String? url;
  final String? pickedPath;
  final bool uploading;

  @override
  Widget build(BuildContext context) {
    final path = pickedPath;
    if (uploading) {
      return _frame(const SizedBox.square(dimension: 22, child: CircularProgressIndicator.adaptive(strokeWidth: 2)));
    }
    if (path != null) return path.toLowerCase().endsWith('.pdf') ? _fileTile() : _picture(context, path);
    if (url != null) {
      return AmansiImageTile(url: url, size: _size, placeholder: AmansiIcons.document, borderRadius: _radius);
    }
    return CustomPaint(
      foregroundPainter: const DashedFramePainter(color: AmansiColors.primary, radius: _radius),
      child: _frame(AmansiIcon(icon, color: AmansiColors.primary)),
    );
  }

  Widget _picture(BuildContext context, String path) => ClipRRect(
    borderRadius: BorderRadius.circular(_radius),
    child: Image.file(
      File(path),
      width: _size,
      height: _size,
      cacheWidth: (_size * MediaQuery.devicePixelRatioOf(context)).round(),
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => _fileTile(),
    ),
  );

  Widget _fileTile() =>
      const AmansiImageTile(url: null, size: _size, placeholder: AmansiIcons.document, borderRadius: _radius);

  Widget _frame(Widget child) => SizedBox.square(
    dimension: _size,
    child: Center(child: child),
  );
}
