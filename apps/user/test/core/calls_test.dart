import 'package:amansi_calls/amansi_calls.dart';
import 'package:amansi_calls/testing.dart';
import 'package:amansi_chat/amansi_chat.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:amansi_network/testing.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:user_app/core/calls/customer_call_overrides.dart';
import 'package:user_app/core/calls/customer_call_scope.dart';
import 'package:user_app/core/chat/customer_chat_overrides.dart';
import 'package:user_app/core/config/customer_env_config.dart';
import 'package:user_app/core/providers/env_config_provider.dart';
import 'package:user_app/core/providers/network_providers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late RecordedKeychain keychain;
  late FakeCallApi api;

  setUp(() {
    keychain = RecordedKeychain();
    api = FakeCallApi();
  });

  Future<void> pump(WidgetTester tester, {bool notifications = true}) async {
    SharedPreferences.setMockInitialValues({'amansi.push.enabled': notifications});
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authTokenStoreProvider.overrideWithValue(AuthTokenStore(actor: ApiActor.customer, storage: keychain)),
          ...callTestOverrides(api: api),
        ],
        child: const CustomerCallScope(child: SizedBox()),
      ),
    );
    await tester.pump();
    await tester.pump();
  }

  testWidgets('calls start for a signed-in person', (tester) async {
    keychain.put('amansi.customer.accessToken', 'a');
    await pump(tester);
    expect(api.requests, contains('availability'));
  });

  testWidgets('calls stay off when signed out', (tester) async {
    await pump(tester);
    expect(api.requests, isEmpty);
  });

  testWidgets('calls stay off when notifications are off', (tester) async {
    keychain.put('amansi.customer.accessToken', 'a');
    await pump(tester, notifications: false);
    expect(api.requests, isEmpty);
  });

  test('the call button stays hidden until the server allows calls', () async {
    final container = ProviderContainer(
      overrides: [
        envConfigProvider.overrideWithValue(CustomerEnvConfig.fromDartDefines()),
        ...customerChatOverrides(),
        ...customerCallOverrides(),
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
