import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import 'review_photo_row.dart';

class ReviewPhotoPicker extends StatelessWidget {
  const ReviewPhotoPicker({
    super.key,
    required this.paths,
    required this.onAdd,
    required this.onRemove,
    this.maxPhotos = 4,
  });

  final List<String> paths;
  final VoidCallback onAdd;
  final ValueChanged<int> onRemove;
  final int maxPhotos;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.reviewPhotosTitle, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
        const SizedBox(height: AmansiSpacing.s),
        for (final (index, path) in paths.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: AmansiSpacing.s),
            child: ReviewPhotoRow(key: ValueKey(path), path: path, number: index + 1, onRemove: () => onRemove(index)),
          ),
        if (paths.length < maxPhotos)
          SizedBox(
            width: double.infinity,
            child: AmansiButton(label: l10n.reviewAddPhoto, secondary: true, compact: true, onPressed: onAdd),
          ),
        const SizedBox(height: AmansiSpacing.xs),
        Text(l10n.reviewPhotosHint, style: const TextStyle(fontSize: 12, color: AmansiColors.textMuted)),
      ],
    );
  }
}
