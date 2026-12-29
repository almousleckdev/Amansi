import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'dashed_frame_painter.dart';

class ApplicationDocumentSlot extends StatelessWidget {
  const ApplicationDocumentSlot({
    super.key,
    required this.icon,
    required this.label,
    required this.caption,
    required this.uploaded,
    required this.uploading,
    required this.onTap,
  });

  static const _size = 52.0;
  static const _radius = 10.0;

  final AmansiIconData icon;
  final String label;
  final String? caption;
  final bool uploaded;
  final bool uploading;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final text = caption;
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: AmansiTappable(
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CustomPaint(
              foregroundPainter: uploaded
                  ? null
                  : const DashedFramePainter(color: AmansiColors.primary, radius: _radius),
              child: Container(
                width: _size,
                height: _size,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: uploaded ? AmansiColors.primary : AmansiColors.surface,
                  borderRadius: BorderRadius.circular(_radius),
                ),
                child: _content(),
              ),
            ),
            if (text != null) ...[
              const SizedBox(height: AmansiSpacing.xs),
              Text(text, style: const TextStyle(fontSize: 11, color: AmansiColors.textPrimary)),
            ],
          ],
        ),
      ),
    );
  }

  Widget _content() {
    if (uploading) {
      return const SizedBox.square(dimension: 22, child: CircularProgressIndicator.adaptive(strokeWidth: 2));
    }
    return AmansiIcon(
      uploaded ? AmansiIcons.check : icon,
      color: uploaded ? AmansiColors.surface : AmansiColors.primary,
    );
  }
}
