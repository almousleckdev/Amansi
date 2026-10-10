import 'package:flutter_riverpod/flutter_riverpod.dart';

typedef ChatIncomingMessageHandler = void Function(String conversationId);

final chatIncomingMessageHandlerProvider = Provider<ChatIncomingMessageHandler>((ref) => (_) {});
