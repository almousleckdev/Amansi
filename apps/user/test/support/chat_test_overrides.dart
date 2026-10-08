import 'package:amansi_chat/amansi_chat.dart';
import 'package:amansi_chat/testing.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

List<Override> chatTestOverrides({FakeChatApi? api, FakeChatSocket? socket}) => [
  chatSelfRoleProvider.overrideWithValue(ChatRole.customer),
  chatApiProvider.overrideWithValue(api ?? FakeChatApi()),
  chatSocketProvider.overrideWithValue(socket ?? FakeChatSocket()),
];
