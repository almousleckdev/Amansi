import 'package:amansi_calls/amansi_calls.dart';
import 'package:amansi_calls/testing.dart';
import 'package:amansi_chat/amansi_chat.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:amansi_network/testing.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:rider_app/core/calls/rider_call_overrides.dart';
import 'package:rider_app/core/calls/rider_call_scope.dart';
import 'package:rider_app/core/chat/rider_chat_overrides.dart';
import 'package:amansi_env_config/amansi_env_config.dart';
import 'package:rider_app/core/providers/env_config_provider.dart';
import 'package:rider_app/core/providers/network_providers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late RecordedKeychain keychain;
  late FakeCallApi api;

  setUp(() {
    keychain = RecordedKeychain();
    api = FakeCallApi();
  });

  Future<void> pump(WidgetTester tester, {bool notifications = true}) async {
    SharedPreferences.setMockInitialValues({'amansi.driver.push.enabled': notifications});
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authTokenStoreProvider.overrideWithValue(AuthTokenStore(actor: ApiActor.driver, storage: keychain)),
          ...callTestOverrides(api: api),
        ],
        child: const RiderCallScope(child: SizedBox()),
      ),
    );
    await tester.pump();
    await tester.pump();
  }

  testWidgets('calls start for a signed-in person', (tester) async {
    keychain.put('amansi.driver.accessToken', 'a');
    await pump(tester);
    expect(api.requests, contains('availability'));
  });

  testWidgets('calls stay off when signed out', (tester) async {
    await pump(tester);
    expect(api.requests, isEmpty);
  });

  testWidgets('calls stay off when notifications are off', (tester) async {
    keychain.put('amansi.driver.accessToken', 'a');
    await pump(tester, notifications: false);
    expect(api.requests, isEmpty);
  });

  test('the call button stays hidden until the server allows calls', () async {
    final container = ProviderContainer(
      overrides: [
        envConfigProvider.overrideWithValue(EnvConfig.fromDartDefines()),
        ...riderChatOverrides(),
        ...riderCallOverrides(),
        callApiProvider.overrideWithValue(api),
      ],
    );
    addTearDown(container.dispose);
    api.available = false;
    await container.read(callAvailabilityProvider.notifier).refresh();
    expect(container.read(chatCallActionProvider), isNull);
    api.available = true;
    await container.read(callAvailabilityProvider.notifier).refresh();
    expect(container.read(chatCallActionProvider), isNotNull);
  });
}
