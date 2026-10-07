import 'dart:io';

import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';

class ReviewPhotoRow extends StatelessWidget {
  const ReviewPhotoRow({super.key, required this.path, required this.number, required this.onRemove});

  static const _thumbnailSize = 48.0;

  final String path;
  final int number;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AmansiSwipeActionRow(
      borderRadius: 12,
      actions: [
        AmansiSwipeAction(
          label: l10n.reviewPhotoRemove,
          icon: AmansiIcons.delete,
          color: AmansiColors.danger,
          onPressed: onRemove,
        ),
      ],
      child: Container(
        padding: const EdgeInsets.all(AmansiSpacing.s),
        decoration: BoxDecoration(color: AmansiColors.surfaceMuted, borderRadius: BorderRadius.circular(12)),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.file(
                File(path),
                width: _thumbnailSize,
                height: _thumbnailSize,
                cacheWidth: 144,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => Container(
                  width: _thumbnailSize,
                  height: _thumbnailSize,
                  color: AmansiColors.surface,
                  child: const AmansiIcon(AmansiIcons.restaurant, color: AmansiColors.textMuted),
                ),
              ),
            ),
            const SizedBox(width: AmansiSpacing.s + 2),
            Expanded(child: Text(l10n.reviewPhotoLabel(number), style: const TextStyle(fontSize: 13.5))),
          ],
        ),
      ),
    );
  }
}
