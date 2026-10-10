import 'package:image_picker/image_picker.dart';

import 'chat_image_picker.dart';
import 'chat_image_source.dart';

class DeviceChatImagePicker implements ChatImagePicker {
  static const _maxDimension = 1600.0;
  static const _quality = 80;

  final ImagePicker _picker = ImagePicker();

  @override
  Future<String?> pick(ChatImageSource source) async {
    final file = await _picker.pickImage(
      source: source == ChatImageSource.camera ? ImageSource.camera : ImageSource.gallery,
      maxWidth: _maxDimension,
      maxHeight: _maxDimension,
      imageQuality: _quality,
    );
    return file?.path;
  }
}
