import 'package:amansi_chat/amansi_chat.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/env_config_provider.dart';
import '../providers/network_providers.dart';

List<Override> riderChatOverrides() => [
  chatSelfRoleProvider.overrideWithValue(ChatRole.rider),
  chatApiProvider.overrideWith(
    (ref) => HttpChatApi(dio: ref.watch(apiClientProvider).dio, basePath: '/api/v1/driver/chat'),
  ),
  chatSocketProvider.overrideWith(
    (ref) => StompChatSocket(
      api: ref.watch(chatApiProvider),
      serverUrl: ref.watch(envConfigProvider).apiBaseUrl,
      selfRole: ChatRole.rider,
    ),
  ),
];
