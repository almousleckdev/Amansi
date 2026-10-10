import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'chat_image_picker.dart';
import 'device_chat_image_picker.dart';

final chatImagePickerProvider = Provider<ChatImagePicker>((ref) => DeviceChatImagePicker());
