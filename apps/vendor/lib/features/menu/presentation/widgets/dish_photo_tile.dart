import 'package:amansi_application_form/amansi_application_form.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

class DishPhotoTile extends StatelessWidget {
  const DishPhotoTile({super.key, required this.label, required this.onTap, this.url, this.path});

  final String label;
  final VoidCallback onTap;
  final String? url;
  final String? path;

  bool get _isPhoto => url != null || path != null;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    excludeSemantics: true,
    onTap: onTap,
    child: AmansiTappable(
      onTap: onTap,
      child: Stack(
        children: [
          ApplicationDocumentPreview(icon: AmansiIcons.camera, url: url, pickedPath: path, uploading: false),
          if (_isPhoto)
            const Positioned(
              top: AmansiSpacing.xs,
              right: AmansiSpacing.xs,
              child: DecoratedBox(
                decoration: BoxDecoration(color: AmansiColors.surface, shape: BoxShape.circle),
                child: Padding(padding: EdgeInsets.all(2), child: AmansiIcon(AmansiIcons.close, size: 16)),
              ),
            ),
        ],
      ),
    ),
  );
}
