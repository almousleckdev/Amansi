import 'package:amansi_chat/amansi_chat.dart';
import 'package:amansi_push/testing.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:user_app/core/chat/customer_chat_overrides.dart';
import 'package:user_app/core/config/env_config.dart';
import 'package:user_app/core/providers/env_config_provider.dart';
import 'package:user_app/core/providers/locale_provider.dart';
import 'package:user_app/core/push/alert_presenter_provider.dart';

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
}
