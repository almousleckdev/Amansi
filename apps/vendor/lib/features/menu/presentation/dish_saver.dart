import '../data/menu_repository.dart';
import 'dish_draft.dart';

class DishSaver {
  const DishSaver(this._repository);

  final MenuRepository _repository;

  Future<void> save(DishDraft draft) async {
    final dishId = await _saveDetails(draft);
    for (final photo in draft.removedPhotos) {
      await _repository.removePhoto(dishId, photo.id);
      draft.photoRemoved(photo);
    }
    for (final path in draft.newPhotoPaths) {
      draft.photoUploaded(path, await _repository.addPhoto(dishId, path));
    }
    for (final sectionId in draft.sectionsToJoin) {
      await _repository.addToSection(sectionId, dishId);
      draft.sectionJoined(sectionId);
    }
    for (final sectionId in draft.sectionsToLeave) {
      await _repository.removeFromSection(sectionId, dishId);
      draft.sectionLeft(sectionId);
    }
    draft.markSaved();
  }

  Future<String> _saveDetails(DishDraft draft) async {
    final details = draft.details;
    final known = draft.saved;
    if (known == null) {
      final created = await _repository.create(details);
      draft.detailsSaved(created);
      return created.id;
    }
    await _repository.update(known, details);
    draft.detailsSaved(known.withDetails(details));
    return known.id;
  }
}
