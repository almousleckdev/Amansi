import 'dart:ui';

import 'package:amansi_chat/amansi_chat.dart';
import 'package:amansi_push/amansi_push.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/settings/presentation/providers/locale_controller.dart';
import '../providers/env_config_provider.dart';
import '../push/alert_presenter_provider.dart';
import '../push/push_preference.dart';
import '../providers/network_providers.dart';

List<Override> riderChatOverrides() => [
  chatSelfRoleProvider.overrideWithValue(ChatRole.rider),
  chatIncomingMessageHandlerProvider.overrideWith(
    (ref) => (conversationId) {
      if (!(ref.read(pushPreferenceProvider).valueOrNull ?? true)) return;
      final language =
          ref.read(localeProvider).valueOrNull?.languageCode ?? PlatformDispatcher.instance.locale.languageCode;
      ref
          .read(alertPresenterProvider)
          .show(
            PushTap(
              type: 'CHAT_MESSAGE',
              conversationId: conversationId,
              title: ChatAlertText.title(language),
              body: ChatAlertText.body(language),
            ),
          );
    },
  ),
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
