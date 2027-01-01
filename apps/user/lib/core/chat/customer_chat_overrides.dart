import 'package:amansi_chat/amansi_chat.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:amansi_push/amansi_push.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/profile/presentation/providers/customer_profile_provider.dart';
import '../providers/env_config_provider.dart';
import '../providers/locale_provider.dart';
import '../push/push_preference.dart';
import '../../features/booking/presentation/screens/booking_screen.dart';
import '../providers/network_providers.dart';

List<Override> customerChatOverrides() => [
  chatBookingPageProvider.overrideWithValue((bookingId) => BookingScreen(bookingId: bookingId)),
  ...chatOverrides(
    actor: ApiActor.customer,
    client: (ref) => ref.watch(apiClientProvider),
    serverUrl: (ref) => ref.watch(envConfigProvider).apiBaseUrl,
    selfAvatarUrl: (ref) => ref.watch(customerProfileProvider).valueOrNull?.avatarUrl,
    onIncomingMessage: (ref, conversationId) {
      if (!(ref.read(pushPreferenceProvider).valueOrNull ?? true)) return;
      final language = AppLanguage.of(ref.read(localeProvider).valueOrNull).locale.languageCode;
      ref.read(alertPresenterProvider).show(chatMessageAlert(conversationId: conversationId, language: language));
    },
  ),
];
