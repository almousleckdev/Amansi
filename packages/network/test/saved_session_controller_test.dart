import 'package:amansi_network/amansi_network.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/memory_token_store.dart';
import 'support/recording_session_controller.dart';

void main() {
  late MemoryTokenStore tokens;
  late RecordingSessionController session;
  late ProviderContainer container;
  late AsyncNotifierProvider<RecordingSessionController, SessionState> provider;

  void start(String? accessToken) {
    tokens = MemoryTokenStore(accessToken);
    session = RecordingSessionController(tokens);
    provider = AsyncNotifierProvider(() => session);
    container = ProviderContainer();
    addTearDown(container.dispose);
  }

  test('a phone that kept its token is signed in, another is not', () async {
    start('access');
    expect(await container.read(provider.future), SessionState.signedIn);
    start(null);
    expect(await container.read(provider.future), SessionState.signedOut);
  });

  test('signing out stops the alerts, tells the server and forgets the token', () async {
    start('access');
    await container.read(provider.future);
    await session.signOut();

    expect(session.steps, ['alerts', 'server:access']);
    expect(tokens.accessToken, isNull);
    expect(container.read(provider).value, SessionState.signedOut);
  });

  test('deleting the account ends the session without a second log out', () async {
    start('access');
    await container.read(provider.future);
    await session.deleteAccount('secret');

    expect(session.steps, ['erase', 'alerts']);
    expect(container.read(provider).value, SessionState.signedOut);
  });

  test('a refused deletion keeps the person signed in', () async {
    start('access');
    await container.read(provider.future);
    session.refusal = const ApiException(kind: ApiErrorKind.conflict);

    await expectLater(session.deleteAccount('secret'), throwsA(isA<ApiException>()));
    expect(tokens.accessToken, 'access');
    expect(container.read(provider).value, SessionState.signedIn);
  });
}
