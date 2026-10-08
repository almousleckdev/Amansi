import 'chat_image_source.dart';

abstract class ChatImagePicker {
  Future<String?> pick(ChatImageSource source);
}
