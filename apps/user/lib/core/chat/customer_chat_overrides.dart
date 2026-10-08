import 'package:amansi_chat/amansi_chat.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/env_config_provider.dart';
import '../providers/network_providers.dart';

List<Override> customerChatOverrides() => [
  chatSelfRoleProvider.overrideWithValue(ChatRole.customer),
  chatApiProvider.overrideWith(
    (ref) => HttpChatApi(dio: ref.watch(apiClientProvider).dio, basePath: '/api/v1/customer/chat'),
  ),
  chatSocketProvider.overrideWith(
    (ref) => StompChatSocket(
      api: ref.watch(chatApiProvider),
      serverUrl: ref.watch(envConfigProvider).apiBaseUrl,
      selfRole: ChatRole.customer,
    ),
  ),
];
