import '../../amansi_chat.dart';

class FakeChatImagePicker implements ChatImagePicker {
  String? next;
  final List<ChatImageSource> asked = [];

  @override
  Future<String?> pick(ChatImageSource source) async {
    asked.add(source);
    return next;
  }
}
