import 'dart:ui';

import 'package:amansi_chat/amansi_chat.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:amansi_push/amansi_push.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/profile/presentation/providers/profile_provider.dart';
import '../../features/settings/presentation/providers/locale_controller.dart';
import '../providers/env_config_provider.dart';
import '../push/push_preference.dart';
import '../providers/network_providers.dart';

List<Override> riderChatOverrides() => chatOverrides(
  actor: ApiActor.driver,
  client: (ref) => ref.watch(apiClientProvider),
  serverUrl: (ref) => ref.watch(envConfigProvider).apiBaseUrl,
  selfAvatarUrl: (ref) => ref.watch(profileProvider).valueOrNull?.profilePhotoUrl,
  onIncomingMessage: (ref, conversationId) {
    if (!(ref.read(pushPreferenceProvider).valueOrNull ?? true)) return;
    final language =
        ref.read(localeProvider).valueOrNull?.languageCode ?? PlatformDispatcher.instance.locale.languageCode;
    ref.read(alertPresenterProvider).show(chatMessageAlert(conversationId: conversationId, language: language));
  },
);
