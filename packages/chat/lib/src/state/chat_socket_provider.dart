import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../realtime/chat_socket.dart';

final chatSocketProvider = Provider<ChatSocket>(
  (ref) => throw UnimplementedError('chatSocketProvider must be overridden'),
);
