import 'package:amansi_chat/amansi_chat.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:amansi_push/amansi_push.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/account/presentation/vendor_account_provider.dart';
import '../providers/env_config_provider.dart';
import '../providers/locale_provider.dart';
import '../providers/network_providers.dart';
import '../push/push_preference.dart';
import '../../features/bookings/presentation/screens/booking_page_screen.dart';

List<Override> vendorChatOverrides() => [
  chatBookingPageProvider.overrideWithValue((bookingId) => BookingPageScreen(bookingId: bookingId)),
  ...chatOverrides(
    actor: ApiActor.vendor,
    client: (ref) => ref.watch(apiClientProvider),
    serverUrl: (ref) => ref.watch(envConfigProvider).apiBaseUrl,
    selfAvatarUrl: (ref) => ref.watch(vendorAccountProvider).valueOrNull?.logoUrl,
    onIncomingMessage: (ref, conversationId) {
      if (!(ref.read(pushPreferenceProvider).valueOrNull ?? true)) return;
      final language = AppLanguage.of(ref.read(localeProvider).valueOrNull).locale.languageCode;
      ref.read(alertPresenterProvider).show(chatMessageAlert(conversationId: conversationId, language: language));
    },
  ),
];
