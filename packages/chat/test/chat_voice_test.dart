import 'package:amansi_chat/amansi_chat.dart';
import 'package:amansi_chat/src/ui/chat_composer.dart';
import 'package:amansi_chat/src/ui/chat_message_voice.dart';
import 'package:amansi_chat/src/ui/chat_recording_bar.dart';
import 'package:amansi_chat/testing.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/chat_harness.dart';

void main() {
  late ChatHarness harness;

  setUp(() => harness = ChatHarness());

  Future<void> open(WidgetTester tester, {TargetPlatform platform = TargetPlatform.android}) async {
    await tester.pumpWidget(
      harness.app(
        const ChatConversationScreen(conversationId: 'c-1'),
        locale: const Locale('fr'),
        platform: platform,
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> recordFor(WidgetTester tester, Duration duration) async {
    await tester.tap(find.byKey(ChatComposer.recordKey));
    await tester.pump();
    harness.now = harness.now.add(duration);
    await tester.pump(const Duration(milliseconds: 200));
  }

  ChatMessage received({int sequence = 1}) => chatMessage(
    sequence: sequence,
    body: '',
    kind: ChatMessageKind.voice,
    voice: ChatVoiceNote.received(url: 'https://audio.test/$sequence.m4a', duration: const Duration(seconds: 14)),
  );

  group('recording', () {
    testWidgets('a voice message is recorded, uploaded and sent', (tester) async {
      await open(tester);

      await recordFor(tester, const Duration(seconds: 4));
      expect(find.text('0:04'), findsOneWidget);
      await tester.tap(find.byKey(ChatRecordingBar.sendKey));
      await tester.pumpAndSettle();

      expect(harness.api.voiceNotes.single.duration, const Duration(seconds: 4));
      expect(harness.api.sentClientIds, hasLength(1));
      expect(find.byType(ChatMessageVoice), findsOneWidget);
      expect(find.byKey(ChatComposer.recordKey), findsOneWidget);
    });

    testWidgets('tapping send twice sends one voice message', (tester) async {
      await open(tester);

      await recordFor(tester, const Duration(seconds: 4));
      await tester.tap(find.byKey(ChatRecordingBar.sendKey));
      await tester.tap(find.byKey(ChatRecordingBar.sendKey), warnIfMissed: false);
      await tester.pumpAndSettle();

      expect(harness.api.sentClientIds, hasLength(1));
      expect(find.textContaining('trop court'), findsNothing);
    });

    testWidgets('nothing plays while recording', (tester) async {
      harness.api.history = [received()];
      await open(tester);

      await recordFor(tester, const Duration(seconds: 2));
      await tester.tap(find.byKey(ChatMessageVoice.playKey));
      await tester.pump();

      expect(harness.player.calls, isEmpty);
    });

    testWidgets('a deleted recording is never sent', (tester) async {
      await open(tester);

      await recordFor(tester, const Duration(seconds: 4));
      await tester.tap(find.byKey(ChatRecordingBar.deleteKey));
      await tester.pumpAndSettle();

      expect(harness.recorder.cancels, 1);
      expect(harness.api.calls, isNot(contains('upload-voice')));
      expect(find.byKey(ChatComposer.inputKey), findsOneWidget);
    });

    testWidgets('a recording shorter than a second is refused with an explanation', (tester) async {
      await open(tester);

      await recordFor(tester, const Duration(milliseconds: 500));
      await tester.tap(find.byKey(ChatRecordingBar.sendKey));
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Message trop court. Enregistrez au moins une seconde.'), findsOneWidget);
      expect(harness.api.voiceNotes, isEmpty);
    });

    testWidgets('the recording stops by itself at two minutes and can still be sent', (tester) async {
      await open(tester);

      await recordFor(tester, const Duration(minutes: 3));
      expect(harness.recorder.stops, 1);
      expect(find.text('2:00'), findsOneWidget);
      await tester.tap(find.byKey(ChatRecordingBar.sendKey));
      await tester.pumpAndSettle();

      expect(harness.recorder.stops, 1);
      expect(harness.api.voiceNotes.single.duration, const Duration(minutes: 2));
    });

    testWidgets('explains what to do when the microphone is refused', (tester) async {
      harness.recorder.allowed = false;
      await open(tester);

      await tester.tap(find.byKey(ChatComposer.recordKey));
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.textContaining('Autorisez le micro'), findsOneWidget);
      expect(find.byType(ChatRecordingBar), findsNothing);
    });

    testWidgets('the microphone gives way to the send button while writing', (tester) async {
      await open(tester);

      await tester.enterText(find.byKey(ChatComposer.inputKey), 'Bonjour');
      await tester.pump();

      expect(find.byKey(ChatComposer.recordKey), findsNothing);
      expect(find.byKey(ChatComposer.sendKey), findsOneWidget);
    });

    testWidgets('a voice message is uploaded once even when sending it has to be retried', (tester) async {
      harness.api.sendFailuresLeft = 1;
      await open(tester);
      await recordFor(tester, const Duration(seconds: 2));
      await tester.tap(find.byKey(ChatRecordingBar.sendKey));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Non envoyé. Touchez pour réessayer'));
      await tester.pumpAndSettle();

      expect(harness.api.voiceNotes, hasLength(1));
      expect(harness.api.sentClientIds, hasLength(2));
    });
  });

  group('listening', () {
    testWidgets('plays, shows the progress, pauses and goes back to the start at the end', (tester) async {
      harness.api.history = [received()];
      await open(tester);
      expect(find.text('0:14'), findsOneWidget);

      await tester.tap(find.byKey(ChatMessageVoice.playKey));
      harness.player.positionController.add(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      expect(find.text('0:05'), findsOneWidget);

      await tester.tap(find.byKey(ChatMessageVoice.playKey));
      await tester.pumpAndSettle();
      expect(harness.player.calls, ['play:https://audio.test/1.m4a', 'pause']);

      harness.player.completionController.add(null);
      await tester.pumpAndSettle();
      expect(find.text('0:14'), findsOneWidget);
    });

    testWidgets('only one voice message plays at a time', (tester) async {
      harness.api.history = [received(), received(sequence: 2)];
      await open(tester);

      await tester.tap(find.byKey(ChatMessageVoice.playKey).first);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(ChatMessageVoice.playKey).last);
      await tester.pumpAndSettle();

      expect(harness.player.calls, hasLength(2));
      expect(find.byIcon(AmansiIcons.pause.icon), findsOneWidget);
    });

    testWidgets('says so when the recording cannot be played', (tester) async {
      harness.api.history = [received()];
      harness.player.failure = Exception('no sound');
      await open(tester);

      await tester.tap(find.byKey(ChatMessageVoice.playKey));
      await tester.pumpAndSettle();

      expect(find.text('Message vocal indisponible'), findsOneWidget);
    });
  });

  testWidgets('the chat list names a voice message', (tester) async {
    harness.api.list = [chatConversation(last: received())];

    await tester.pumpWidget(harness.app(const ChatListScreen(), locale: const Locale('fr')));
    await tester.pumpAndSettle();

    expect(find.text('Message vocal'), findsOneWidget);
  });

  testWidgets('no Material button appears in the composer or the voice message on an iPhone', (tester) async {
    harness.api.history = [received()];
    await open(tester, platform: TargetPlatform.iOS);

    expect(find.byType(IconButton), findsNothing);
    expect(find.byType(LinearProgressIndicator), findsNothing);
  });

  test('reads a voice message sent by the server', () {
    final message = ChatMessage.fromJson({
      'id': 'm-1',
      'conversationId': 'c-1',
      'sequence': 1,
      'senderRole': 'VENDOR',
      'kind': 'VOICE',
      'voiceUrl': 'https://audio.test/1.m4a',
      'voiceDurationMs': 4200,
      'createdAt': '2026-10-08T12:00:00Z',
      'clientMessageId': 'k',
    });

    expect(message.kind, ChatMessageKind.voice);
    expect(message.voice!.duration, const Duration(milliseconds: 4200));
  });
}
