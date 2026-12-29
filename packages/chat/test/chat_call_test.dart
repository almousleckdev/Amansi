import 'package:amansi_chat/amansi_chat.dart';
import 'package:amansi_chat/src/voice/chat_playback_controller.dart';
import 'package:amansi_chat/src/voice/chat_recording_controller.dart';
import 'package:amansi_chat/src/voice/chat_recording_start.dart';
import 'package:amansi_chat/testing.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/chat_harness.dart';
import 'support/recording_call_action.dart';

void main() {
  late ChatHarness harness;
  late RecordingCallAction calls;

  setUp(() {
    harness = ChatHarness();
    calls = RecordingCallAction();
    harness.api.detail = chatConversation(counterpartRole: ChatRole.rider, name: 'Moussa');
  });

  ChatMessage entry(ChatCallOutcome outcome, {bool mine = false, Duration? duration}) => chatMessage(
    sequence: 1,
    mine: mine,
    sender: ChatRole.rider,
    body: 'Appel vocal',
    kind: ChatMessageKind.call,
    call: ChatCallNote(outcome: outcome, duration: duration),
  );

  Future<void> pump(WidgetTester tester, {ChatCallAction? action, Locale locale = const Locale('en')}) async {
    harness.extra = [chatCallActionProvider.overrideWithValue(action)];
    await tester.pumpWidget(harness.app(const ChatConversationScreen(conversationId: 'c-1'), locale: locale));
    await tester.pumpAndSettle();
  }

  test('a call entry is read with its outcome and length', () {
    final message = ChatMessage.fromJson({
      'id': 'm-1',
      'conversationId': 'c-1',
      'sequence': 4,
      'senderRole': 'RIDER',
      'mine': false,
      'kind': 'CALL',
      'body': 'Appel vocal',
      'callOutcome': 'ANSWERED',
      'callDurationMs': 92000,
      'createdAt': '2026-12-28T12:00:00Z',
      'clientMessageId': 'x',
    });

    expect(message.kind, ChatMessageKind.call);
    expect(message.call?.outcome, ChatCallOutcome.answered);
    expect(message.call?.duration, const Duration(seconds: 92));
  });

  testWidgets('an answered call shows its direction and length and not the raw text', (tester) async {
    harness.api.history = [entry(ChatCallOutcome.answered, mine: true, duration: const Duration(seconds: 92))];
    await pump(tester, action: calls);

    expect(find.text('Outgoing call'), findsOneWidget);
    expect(find.text('Answered · 1:32'), findsOneWidget);
    expect(find.text('Call again'), findsNothing);
    expect(find.text('Appel vocal'), findsNothing);
    expect(find.text('Call back'), findsNothing);
  });

  testWidgets('a missed call can be called back', (tester) async {
    harness.api.history = [entry(ChatCallOutcome.missed)];
    await pump(tester, action: calls);

    expect(find.text('Missed call'), findsOneWidget);
    await tester.tap(find.text('Call back'));
    expect(calls.called, ['c-1']);
  });

  testWidgets('a call nobody answered is shown to the caller as no answer', (tester) async {
    harness.api.history = [entry(ChatCallOutcome.missed, mine: true)];
    await pump(tester, action: calls, locale: const Locale('fr'));

    expect(find.text('Appel sortant'), findsOneWidget);
    expect(find.text('Sans réponse'), findsOneWidget);
    await tester.tap(find.text('Appel sortant'));
    expect(calls.called, ['c-1']);
    await tester.tap(find.text('Rappeler'));
    expect(calls.called, ['c-1', 'c-1']);
  });

  testWidgets('the call button appears only when calls are possible', (tester) async {
    await pump(tester);
    expect(find.byKey(ChatCallButton.buttonKey), findsNothing);
    await tester.pumpWidget(const SizedBox());

    await pump(tester, action: calls);
    await tester.tap(find.byKey(ChatCallButton.buttonKey));
    expect(calls.called, ['c-1']);
  });

  testWidgets('a finished chat offers no call', (tester) async {
    harness.api.detail = chatConversation(
      counterpartRole: ChatRole.rider,
      ended: true,
      canSend: false,
      blockedCode: 'CHAT_ENDED',
    );
    harness.api.history = [entry(ChatCallOutcome.missed)];
    await pump(tester, action: calls);

    expect(find.byKey(ChatCallButton.buttonKey), findsNothing);
    expect(find.text('Call back'), findsNothing);
  });

  testWidgets('a restaurant chat offers no call', (tester) async {
    harness.api.detail = chatConversation();
    await pump(tester, action: calls);

    expect(find.byKey(ChatCallButton.buttonKey), findsNothing);
  });

  testWidgets('the list says it was a call', (tester) async {
    harness.api.list = [chatConversation(last: entry(ChatCallOutcome.missed))];
    await tester.pumpWidget(harness.app(const ChatListScreen(), locale: const Locale('en')));
    await tester.pumpAndSettle();

    expect(find.text('Missed call'), findsOneWidget);
  });

  test('a call stops the voice message being played and blocks a new recording', () async {
    final busy = StateProvider<bool>((ref) => false);
    final container = ProviderContainer(
      overrides: [...harness.overrides, chatAudioBusyProvider.overrideWith((ref) => ref.watch(busy))],
    );
    addTearDown(container.dispose);
    container.listen(chatPlaybackProvider, (_, _) {});
    container.listen(chatRecordingProvider, (_, _) {});
    final voice = chatMessage(
      sequence: 1,
      kind: ChatMessageKind.voice,
      voice: ChatVoiceNote.received(url: 'https://audio.test/a.m4a', duration: const Duration(seconds: 5)),
    );
    await container.read(chatPlaybackProvider.notifier).toggle(voice);
    expect(container.read(chatPlaybackProvider).playing, isTrue);

    container.read(busy.notifier).state = true;
    await pumpEventQueue();

    expect(container.read(chatPlaybackProvider).playing, isFalse);
    expect(await container.read(chatRecordingProvider.notifier).start(), ChatRecordingStart.failed);
    await container.read(chatPlaybackProvider.notifier).toggle(voice);
    expect(container.read(chatPlaybackProvider).playing, isFalse);
  });

  test('a call throws away the recording in progress', () async {
    final busy = StateProvider<bool>((ref) => false);
    final container = ProviderContainer(
      overrides: [...harness.overrides, chatAudioBusyProvider.overrideWith((ref) => ref.watch(busy))],
    );
    addTearDown(container.dispose);
    container.listen(chatRecordingProvider, (_, _) {});
    await container.read(chatRecordingProvider.notifier).start();
    expect(container.read(chatRecordingProvider), isNotNull);

    container.read(busy.notifier).state = true;
    await pumpEventQueue();

    expect(container.read(chatRecordingProvider), isNull);
  });

  testWidgets('only a missed call counts as unread and raises an alert', (tester) async {
    final alerts = <String>[];
    harness.api.list = [chatConversation()];
    harness.extra = [chatIncomingMessageHandlerProvider.overrideWithValue(alerts.add)];
    await tester.pumpWidget(
      harness.app(const ChatConnectionScope(child: ChatListScreen()), locale: const Locale('en')),
    );
    await tester.pumpAndSettle();

    harness.socket.emit(
      ChatEvent(type: ChatEventType.message, conversationId: 'c-1', message: entry(ChatCallOutcome.answered)),
    );
    await tester.pumpAndSettle();
    expect(alerts, isEmpty);
    expect(find.byKey(const Key('chat_tile_unread')), findsNothing);

    harness.socket.emit(
      ChatEvent(type: ChatEventType.message, conversationId: 'c-1', message: entry(ChatCallOutcome.missed)),
    );
    await tester.pumpAndSettle();
    expect(alerts, ['c-1']);
    expect(find.byKey(const Key('chat_tile_unread')), findsOneWidget);
  });
}
