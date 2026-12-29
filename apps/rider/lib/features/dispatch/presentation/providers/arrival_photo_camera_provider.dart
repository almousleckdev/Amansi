import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

typedef ArrivalPhotoCamera = Future<String?> Function();

Future<String?> _takePhoto() async {
  final photo = await ImagePicker().pickImage(source: ImageSource.camera, maxWidth: 1600, imageQuality: 80);
  return photo?.path;
}

final arrivalPhotoCameraProvider = Provider<ArrivalPhotoCamera>((ref) => _takePhoto);
