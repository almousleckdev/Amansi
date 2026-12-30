import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/widgets.dart';

import '../../../core/forms/form_draft.dart';
import '../data/dish.dart';
import '../data/dish_details.dart';
import '../data/dish_photo.dart';

class DishDraft extends FormDraft {
  DishDraft({Dish? dish, Set<String> sectionIds = const {}})
    : _saved = dish,
      _savedSectionIds = sectionIds,
      _sectionIds = sectionIds,
      _categoryId = dish?.details.categoryId,
      _photos = dish?.photos ?? const [],
      name = TextEditingController(text: dish?.name),
      price = TextEditingController(text: dish?.price.amountMinorUnits.toString()),
      description = TextEditingController(text: dish?.details.description) {
    markSaved();
    for (final field in [name, price, description]) {
      field.addListener(notifyListeners);
    }
  }

  static const longestName = 120;
  static const longestDescription = 1000;
  static const _currency = 'XOF';

  final TextEditingController name;
  final TextEditingController price;
  final TextEditingController description;

  Dish? _saved;
  Set<String> _savedSectionIds;
  Set<String> _sectionIds;
  String? _categoryId;
  List<DishPhoto> _photos;
  List<DishPhoto> _removedPhotos = const [];
  List<String> _newPhotoPaths = const [];

  Dish? get saved => _saved;
  String? get categoryId => _categoryId;
  Set<String> get sectionIds => _sectionIds;
  List<DishPhoto> get photos => _photos;
  List<DishPhoto> get removedPhotos => _removedPhotos;
  List<String> get newPhotoPaths => _newPhotoPaths;
  Set<String> get sectionsToJoin => _sectionIds.difference(_savedSectionIds);
  Set<String> get sectionsToLeave => _savedSectionIds.difference(_sectionIds);
  int get photoCount => _photos.length + _newPhotoPaths.length;
  String get currency => _saved?.price.currency ?? _currency;
  int get photosLeft => Dish.maximumPhotos - photoCount;
  bool get canAddPhoto => photosLeft > 0;

  @override
  List<Object?> get content => [
    name.text.trim(),
    price.text,
    description.text.trim(),
    _categoryId,
    ...[..._sectionIds]..sort(),
    ..._photos.map((photo) => photo.id),
    ..._newPhotoPaths,
  ];

  @override
  bool get isComplete => name.text.trim().isNotEmpty && int.tryParse(price.text) != null && _categoryId != null;

  DishDetails get details {
    final text = description.text.trim();
    return DishDetails(
      name: name.text.trim(),
      description: text.isEmpty ? null : text,
      price: MoneyDto(amountMinorUnits: int.parse(price.text), currency: currency),
      categoryId: _categoryId!,
    );
  }

  void chooseCategory(String id) {
    _categoryId = id;
    notifyListeners();
  }

  void toggleSection(String id) {
    _sectionIds = _sectionIds.contains(id) ? _sectionIds.difference({id}) : {..._sectionIds, id};
    notifyListeners();
  }

  void addPhotos(List<String> paths) {
    if (paths.isEmpty) return;
    _newPhotoPaths = [..._newPhotoPaths, ...paths.take(photosLeft)];
    notifyListeners();
  }

  void discardNewPhoto(String path) {
    _newPhotoPaths = [..._newPhotoPaths]..remove(path);
    notifyListeners();
  }

  void removePhoto(DishPhoto photo) {
    _photos = [..._photos]..remove(photo);
    _removedPhotos = [..._removedPhotos, photo];
    notifyListeners();
  }

  void detailsSaved(Dish dish) => _saved = dish;

  void photoRemoved(DishPhoto photo) => _removedPhotos = [..._removedPhotos]..remove(photo);

  void photoUploaded(String path, DishPhoto photo) {
    _photos = [..._photos, photo];
    discardNewPhoto(path);
  }

  void sectionJoined(String id) => _savedSectionIds = {..._savedSectionIds, id};

  void sectionLeft(String id) => _savedSectionIds = _savedSectionIds.difference({id});

  @override
  void dispose() {
    for (final field in [name, price, description]) {
      field.dispose();
    }
    super.dispose();
  }
}
