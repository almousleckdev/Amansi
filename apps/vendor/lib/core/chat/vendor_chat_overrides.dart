import 'package:amansi_chat/amansi_chat.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:amansi_push/amansi_push.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/app.dart';
import '../../features/account/presentation/vendor_account_provider.dart';
import '../providers/env_config_provider.dart';
import '../providers/network_providers.dart';

List<Override> vendorChatOverrides() => chatOverrides(
  actor: ApiActor.vendor,
  client: (ref) => ref.watch(apiClientProvider),
  serverUrl: (ref) => ref.watch(envConfigProvider).apiBaseUrl,
  selfAvatarUrl: (ref) => ref.watch(vendorAccountProvider).valueOrNull?.logoUrl,
  onIncomingMessage: (ref, conversationId) => ref
      .read(alertPresenterProvider)
      .show(chatMessageAlert(conversationId: conversationId, language: VendorApp.defaultLocale.languageCode)),
);
