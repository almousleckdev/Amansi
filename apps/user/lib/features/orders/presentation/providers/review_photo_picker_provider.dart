import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

typedef PickReviewPhoto = Future<String?> Function();

final reviewPhotoPickerProvider = Provider<PickReviewPhoto>((ref) {
  return () async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 85, maxWidth: 1600);
    return picked?.path;
  };
});
