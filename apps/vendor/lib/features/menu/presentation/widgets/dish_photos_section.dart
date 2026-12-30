import 'package:amansi_application_form/amansi_application_form.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/document_picker_provider.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/dish.dart';
import '../dish_draft.dart';
import 'dish_photo_tile.dart';

class DishPhotosSection extends ConsumerWidget {
  const DishPhotosSection({super.key, required this.draft});

  final DishDraft draft;

  Future<void> _add(BuildContext context, WidgetRef ref) async {
    final paths = await ref.read(documentPickerProvider).pickPhotos(context, limit: draft.photosLeft);
    if (context.mounted) draft.addPhotos(paths);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return ApplicationSection(
      title: l10n.dishPhotosTitle,
      children: [
        Text(
          l10n.dishPhotosMessage(draft.photoCount, Dish.maximumPhotos),
          style: const TextStyle(fontSize: 13, color: AmansiColors.textMuted),
        ),
        Wrap(
          spacing: AmansiSpacing.s,
          runSpacing: AmansiSpacing.s,
          children: [
            for (final photo in draft.photos)
              DishPhotoTile(
                key: ValueKey(photo.id),
                label: l10n.removePhotoAction,
                url: photo.url,
                onTap: () => draft.removePhoto(photo),
              ),
            for (final path in draft.newPhotoPaths)
              DishPhotoTile(
                key: ValueKey(path),
                label: l10n.removePhotoAction,
                path: path,
                onTap: () => draft.discardNewPhoto(path),
              ),
            if (draft.canAddPhoto) DishPhotoTile(label: l10n.addPhotoAction, onTap: () => _add(context, ref)),
          ],
        ),
      ],
    );
  }
}
