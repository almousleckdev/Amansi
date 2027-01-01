import 'package:amansi_chat/amansi_chat.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final (actor, role, path) in [
    (ApiActor.customer, ChatRole.customer, '/api/v1/customer/chat'),
    (ApiActor.driver, ChatRole.rider, '/api/v1/driver/chat'),
    (ApiActor.vendor, ChatRole.vendor, '/api/v1/vendor/chat'),
  ]) {
    test('the ${actor.name} app chats as itself, through its own address', () {
      final incoming = <String>[];
      final container = ProviderContainer(
        overrides: chatOverrides(
          actor: actor,
          client: (_) => ApiClient(baseUrl: 'http://localhost'),
          serverUrl: (_) => 'http://localhost',
          selfAvatarUrl: (_) => 'https://img.test/me.png',
          onIncomingMessage: (_, conversationId) => incoming.add(conversationId),
        ),
      );
      addTearDown(container.dispose);
      container.listen(chatSelfAvatarUrlProvider, (_, _) {});

      container.read(chatIncomingMessageHandlerProvider)('c-7');

      expect(container.read(chatSelfRoleProvider), role);
      expect((container.read(chatApiProvider) as HttpChatApi).basePath, path);
      expect((container.read(chatSocketProvider) as TopicChatSocket).selfRole, role);
      expect(container.read(chatSelfAvatarUrlProvider), 'https://img.test/me.png');
      expect(incoming, ['c-7']);
    });
  }
}
