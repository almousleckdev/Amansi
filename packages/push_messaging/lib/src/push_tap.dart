class PushTap {
  const PushTap({required this.type, this.notificationId, this.conversationId, this.title, this.body});

  final String type;
  final String? notificationId;
  final String? conversationId;
  final String? title;
  final String? body;
}
