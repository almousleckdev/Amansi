import 'package:amansi_chat/amansi_chat.dart';
import 'package:amansi_push/amansi_push.dart';
import 'package:amansi_push/testing.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:user_app/core/chat/customer_chat_overrides.dart';
import 'package:user_app/core/config/env_config.dart';
import 'package:user_app/core/providers/env_config_provider.dart';
import 'package:user_app/core/providers/locale_provider.dart';
import 'package:user_app/core/providers/network_providers.dart';
import 'package:user_app/features/booking/presentation/screens/booking_screen.dart';
import 'package:user_app/features/profile/data/customer_profile_dto.dart';
import 'package:user_app/features/profile/presentation/providers/customer_profile_provider.dart';

import '../../features/profile/support/fakes.dart';

void main() {
  ProviderContainer containerWith(FakeAlertPresenter alerts) {
    final container = ProviderContainer(
      overrides: [
        ...customerChatOverrides(),
        envConfigProvider.overrideWithValue(
          const EnvConfig(apiBaseUrl: 'http://localhost:8080', environment: 'test', placesApiKey: 'k'),
        ),
        alertPresenterProvider.overrideWithValue(alerts),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  test('a chat message that arrives while the app is open raises an alert in the saved language', () async {
    SharedPreferences.setMockInitialValues({'amansi.locale': 'fr'});
    final alerts = FakeAlertPresenter();
    final container = containerWith(alerts);
    await container.read(localeProvider.future);

    container.read(chatIncomingMessageHandlerProvider)('c-7');

    expect(alerts.shown.single.type, 'CHAT_MESSAGE');
    expect(alerts.shown.single.conversationId, 'c-7');
    expect(alerts.shown.single.title, 'Nouveau message');
  });

  test('the alert is in English when the customer chose English', () async {
    SharedPreferences.setMockInitialValues({'amansi.locale': 'en'});
    final alerts = FakeAlertPresenter();
    final container = containerWith(alerts);
    await container.read(localeProvider.future);

    container.read(chatIncomingMessageHandlerProvider)('c-7');

    expect(alerts.shown.single.title, 'New message');
  });

  test('the customer sees their own profile picture in the chat', () async {
    final container = ProviderContainer(
      overrides: [
        ...customerChatOverrides(),
        customerProfileRepositoryProvider.overrideWithValue(FakeCustomerProfileRepository()),
      ],
    );
    addTearDown(container.dispose);
    container.listen(chatSelfAvatarUrlProvider, (_, _) {});

    final profile = await container.read(customerProfileProvider.future);
    container.read(customerProfileProvider.notifier).state = AsyncData(
      CustomerProfileDto(id: profile.id, phoneNumber: profile.phoneNumber, avatarUrl: 'https://img.test/me.png'),
    );

    expect(container.read(chatSelfAvatarUrlProvider), 'https://img.test/me.png');
  });

  test('the booking at the top of a chat leads to that booking', () {
    final page = containerWith(FakeAlertPresenter()).read(chatBookingPageProvider)!('b-1');

    expect((page as BookingScreen).bookingId, 'b-1');
  });
}
