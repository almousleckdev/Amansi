import 'package:amansi_chat/amansi_chat.dart';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:amansi_chat/testing.dart';
import 'support/chat_harness.dart';

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  late ChatHarness harness;
  late ProviderContainer container;

  setUp(() {
    harness = ChatHarness();
    container = harness.container();
    addTearDown(container.dispose);
  });

  test('starts from the number the server reports', () async {
    harness.api.unread = 4;

    expect(await container.read(chatUnreadProvider.future), 4);
  });

  test('refreshes when a message from the other side arrives, not for my own', () async {
    harness.api.unread = 0;
    container.listen(chatUnreadProvider, (_, _) {});
    await container.read(chatUnreadProvider.future);
    harness.api.unread = 1;

    harness.socket.emit(
      ChatEvent(type: ChatEventType.message, conversationId: 'c-1', message: chatMessage(sequence: 1, mine: true)),
    );
    await Future<void>.delayed(const Duration(milliseconds: 600));
    expect(container.read(chatUnreadProvider).requireValue, 0);

    harness.socket.emit(
      ChatEvent(type: ChatEventType.message, conversationId: 'c-1', message: chatMessage(sequence: 2)),
    );
    await Future<void>.delayed(const Duration(milliseconds: 600));
    expect(container.read(chatUnreadProvider).requireValue, 1);
  });

  test('a burst of messages asks the server once', () async {
    container.listen(chatUnreadProvider, (_, _) {});
    await container.read(chatUnreadProvider.future);
    harness.api.calls.clear();

    for (var sequence = 1; sequence <= 5; sequence++) {
      harness.socket.emit(
        ChatEvent(
          type: ChatEventType.message,
          conversationId: 'c-1',
          message: chatMessage(sequence: sequence),
        ),
      );
    }
    await Future<void>.delayed(const Duration(milliseconds: 700));

    expect(harness.api.calls.where((call) => call == 'unread'), hasLength(1));
  });

  test('refreshes when the connection comes back', () async {
    container.listen(chatUnreadProvider, (_, _) {});
    await container.read(chatUnreadProvider.future);
    harness.api.unread = 2;

    harness.socket.setConnected(true);
    await Future<void>.delayed(const Duration(milliseconds: 600));

    expect(container.read(chatUnreadProvider).requireValue, 2);
  });

  test('refreshes when the app is opened again', () async {
    container.listen(chatUnreadProvider, (_, _) {});
    harness.api.unread = 2;
    await container.read(chatUnreadProvider.future);
    harness.api.unread = 0;

    binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await Future<void>.delayed(const Duration(milliseconds: 600));

    expect(container.read(chatUnreadProvider).requireValue, 0);
  });

  test('a chat read just before leaving it is no longer counted', () async {
    harness.api.history = [chatMessage(sequence: 1)];
    harness.api.unread = 1;
    container.listen(chatUnreadProvider, (_, _) {});
    await container.read(chatUnreadProvider.future);
    final chat = container.listen(conversationProvider('c-1'), (_, _) {});
    await container.read(conversationProvider('c-1').future);

    final reading = container.read(conversationProvider('c-1').notifier).markRead();
    harness.api.unread = 0;
    chat.close();
    await reading;
    await Future<void>.delayed(const Duration(milliseconds: 50));

    expect(container.read(chatUnreadProvider).requireValue, 0);
  });

  test('a chat read after a notification arrived is no longer counted', () async {
    harness.api.unread = 3;
    container.listen(chatUnreadProvider, (_, _) {});
    await container.read(chatUnreadProvider.future);
    container.invalidate(chatUnreadProvider);
    expect(await container.read(chatUnreadProvider.future), 3);

    harness.api.unread = 0;
    await container.read(chatUnreadProvider.notifier).refresh();

    expect(container.read(chatUnreadProvider).requireValue, 0);
  });
}
