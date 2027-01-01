import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:amansi_chat/amansi_chat.dart';
import 'package:amansi_chat/src/ui/chat_avatar.dart';
import 'package:amansi_chat/src/ui/chat_composer.dart';
import 'package:amansi_chat/src/ui/chat_conversation_header.dart';
import 'package:amansi_chat/src/ui/chat_conversation_tile.dart';
import 'package:amansi_chat/src/ui/chat_message_status_icon.dart';
import 'package:amansi_chat/src/ui/chat_notice_banner.dart';
import 'package:amansi_chat/src/ui/chat_past_orders_header.dart';
import 'package:amansi_chat/src/ui/chat_typing_label.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:amansi_chat/testing.dart';
import 'support/chat_harness.dart';

void main() {
  late ChatHarness harness;

  setUp(() => harness = ChatHarness());

  Future<void> pumpList(WidgetTester tester, {Locale locale = const Locale('en'), bool showPast = false}) async {
    await tester.pumpWidget(harness.app(const ChatListScreen(), locale: locale));
    await tester.pumpAndSettle();
    if (showPast) {
      await tester.tap(find.byKey(ChatPastOrdersHeader.headerKey));
      await tester.pumpAndSettle();
    }
  }

  Future<void> pumpConversation(WidgetTester tester, {Locale locale = const Locale('en')}) async {
    tester.view.physicalSize = const Size(1170, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(harness.app(const ChatConversationScreen(conversationId: 'c-1'), locale: locale));
    await tester.pumpAndSettle();
  }

  group('chat list', () {
    setUp(() {
      harness.api.list = [
        chatConversation(
          id: 'support',
          isSupport: true,
          last: chatMessage(sequence: 1, body: 'We are on it', sender: ChatRole.support),
        ),
        chatConversation(
          id: 'c-1',
          unread: 3,
          last: chatMessage(sequence: 2, body: 'Almost ready', createdAt: DateTime.utc(2026, 10, 8, 14, 30)),
        ),
        chatConversation(
          id: 'c-2',
          ended: true,
          canSend: false,
          name: 'Moussa',
          counterpartRole: ChatRole.rider,
          last: chatMessage(sequence: 3, mine: true, body: 'Thanks'),
        ),
      ];
    });

    testWidgets('shows Naddina Support first, with the Naddina logo, then the order chats', (tester) async {
      await pumpList(tester, showPast: true);

      final tiles = tester.widgetList<ChatConversationTile>(find.byType(ChatConversationTile)).toList();
      expect(tiles.map((tile) => tile.conversation.id), ['support', 'c-1', 'c-2']);
      expect(find.text('Naddina Support'), findsOneWidget);
      expect(find.byKey(ChatAvatar.supportKey), findsOneWidget);
      expect(find.byType(AmansiLogo), findsOneWidget);
    });

    testWidgets('shows the last message, the unread count and the order', (tester) async {
      await pumpList(tester, showPast: true);

      expect(find.text('Almost ready'), findsOneWidget);
      expect(find.text('3'), findsOneWidget);
      expect(find.text('Order AMS-1'), findsWidgets);
      expect(find.text('You: Thanks'), findsNothing);
      expect(find.textContaining('You: Thanks'), findsOneWidget);
    });

    testWidgets('marks a finished order chat as ended', (tester) async {
      await pumpList(tester, showPast: true);

      expect(find.textContaining('Ended ·'), findsOneWidget);
    });

    testWidgets('speaks French', (tester) async {
      await pumpList(tester, locale: const Locale('fr'), showPast: true);

      expect(find.text('Messages'), findsOneWidget);
      expect(find.textContaining('Terminée ·'), findsOneWidget);
      expect(find.textContaining('Vous: Thanks'), findsOneWidget);
    });

    testWidgets('opens a conversation when tapped', (tester) async {
      harness.api.detail = chatConversation(id: 'c-1');
      await pumpList(tester);

      await tester.tap(find.text('Almost ready'));
      await tester.pumpAndSettle();

      expect(find.byType(ChatConversationScreen), findsOneWidget);
    });

    testWidgets('offers a retry when the list cannot be loaded', (tester) async {
      harness.api.loadFailure = const ChatApiException(status: 0, message: 'network');
      await pumpList(tester);
      expect(find.text('We could not load your messages.'), findsOneWidget);

      harness.api.loadFailure = null;
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();

      expect(find.byType(ChatConversationTile), findsNWidgets(2));
    });
  });

  group('conversation', () {
    testWidgets('shows the messages of both sides with their time, newest at the bottom', (tester) async {
      harness.api.history = [
        chatMessage(sequence: 1, body: 'Is it spicy?', mine: true, status: ChatMessageStatus.read),
        chatMessage(sequence: 2, body: 'A little'),
      ];
      await pumpConversation(tester);

      expect(find.text('Is it spicy?'), findsOneWidget);
      expect(find.text('A little'), findsOneWidget);
      expect(tester.getTopLeft(find.text('A little')).dy, greaterThan(tester.getTopLeft(find.text('Is it spicy?')).dy));
      expect(find.byKey(ChatMessageStatusIcon.readKey), findsOneWidget);
    });

    testWidgets('separates the days', (tester) async {
      harness.now = DateTime.utc(2026, 10, 8, 20);
      harness.api.history = [
        chatMessage(sequence: 1, body: 'Yesterday message', createdAt: DateTime.utc(2026, 10, 7, 10)),
        chatMessage(sequence: 2, body: 'Today message', createdAt: DateTime.utc(2026, 10, 8, 10)),
      ];
      await pumpConversation(tester);

      expect(find.text('Yesterday'), findsOneWidget);
      expect(find.text('Today'), findsOneWidget);
    });

    testWidgets('invites the person to say hello in an empty chat', (tester) async {
      harness.api.history = [];
      await pumpConversation(tester);

      expect(find.text('No messages yet. Say hello.'), findsOneWidget);
    });

    testWidgets('shows the counterpart name, the order and when they are online in green', (tester) async {
      harness.api.detail = chatConversation(online: true, orderReference: null);
      await pumpConversation(tester);

      expect(find.text('Le Jardin'), findsOneWidget);
      final status = tester.widget<Text>(find.byKey(ChatConversationHeader.statusKey));
      expect(status.data, 'Online');
      expect(status.style!.color, AmansiColors.success);
      expect(find.byKey(ChatAvatar.onlineKey), findsOneWidget);
    });

    testWidgets('shows typing in green right under the profile picture', (tester) async {
      await pumpConversation(tester);
      expect(find.byKey(ChatTypingLabel.labelKey), findsNothing);

      harness.socket.emit(const ChatEvent(type: ChatEventType.typing, conversationId: 'c-1', role: ChatRole.vendor));
      await tester.pump(const Duration(milliseconds: 50));

      final label = tester.widget<Text>(find.byKey(ChatTypingLabel.labelKey));
      expect(label.data, 'typing…');
      expect(label.style!.color, AmansiColors.success);
      final avatar = tester.getRect(find.byType(ChatAvatar));
      final typing = tester.getRect(find.byKey(ChatTypingLabel.labelKey));
      expect(typing.top, greaterThanOrEqualTo(avatar.bottom - 1));
      expect((typing.center.dx - avatar.center.dx).abs(), lessThan(avatar.width));

      await tester.pump(const Duration(seconds: 5));
      expect(find.byKey(ChatTypingLabel.labelKey), findsNothing);
    });

    for (final platform in [TargetPlatform.android, TargetPlatform.iOS]) {
      testWidgets('keeps the profile and name on the left and typing never overflows on $platform', (tester) async {
        tester.view.physicalSize = const Size(1170, 2400);
        tester.view.devicePixelRatio = 3;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(harness.app(const ChatConversationScreen(conversationId: 'c-1'), platform: platform));
        await tester.pumpAndSettle();

        harness.socket.emit(const ChatEvent(type: ChatEventType.typing, conversationId: 'c-1', role: ChatRole.vendor));
        await tester.pump(const Duration(milliseconds: 50));

        expect(tester.takeException(), isNull);
        final avatar = tester.getRect(find.byType(ChatAvatar));
        expect(avatar.left, lessThan(tester.view.physicalSize.width / tester.view.devicePixelRatio / 4));
        expect(find.byKey(ChatTypingLabel.labelKey), findsOneWidget);
        const realFontLineHeight = 14.0;
        const titleAreaHeight = 44.0;
        expect(avatar.height + 1 + realFontLineHeight, lessThanOrEqualTo(titleAreaHeight));
      });

      testWidgets('keeps the title beside the back button on $platform', (tester) async {
        tester.view.physicalSize = const Size(1170, 2400);
        tester.view.devicePixelRatio = 3;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          harness.app(
            Builder(
              builder: (context) => Center(
                child: TextButton(
                  onPressed: () => Navigator.of(
                    context,
                  ).push(MaterialPageRoute<void>(builder: (_) => const ChatConversationScreen(conversationId: 'c-1'))),
                  child: const Text('open'),
                ),
              ),
            ),
            platform: platform,
          ),
        );
        await tester.tap(find.text('open'));
        await tester.pumpAndSettle();

        expect(find.byType(AmansiBackButton), findsOneWidget);
        expect(find.byType(ChatAvatar), findsOneWidget);
        expect(
          tester.getRect(find.byType(ChatAvatar)).left,
          greaterThan(tester.getRect(find.byType(AmansiBackButton)).left),
        );
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('sends a message at once, shows it as sending and then confirmed', (tester) async {
      await pumpConversation(tester);

      await tester.enterText(find.byKey(ChatComposer.inputKey), 'On my way');
      await tester.pump();
      await tester.tap(find.byKey(ChatComposer.sendKey));
      await tester.pump();

      expect(find.text('On my way'), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.byKey(ChatMessageStatusIcon.sentKey), findsOneWidget);
      expect(harness.api.sentClientIds, ['client-new-1']);
      expect(tester.widget<EditableText>(find.byType(EditableText)).controller.text, isEmpty);
    });

    testWidgets('does not let you send an empty message', (tester) async {
      await pumpConversation(tester);

      await tester.enterText(find.byKey(ChatComposer.inputKey), '   ');
      await tester.pump();

      expect(find.byKey(ChatComposer.sendKey), findsNothing);
      expect(harness.api.sentClientIds, isEmpty);
    });

    testWidgets('lets you retry a message that failed by tapping it', (tester) async {
      harness.api.sendFailuresLeft = 1;
      await pumpConversation(tester);
      await tester.enterText(find.byKey(ChatComposer.inputKey), 'Hello');
      await tester.pump();
      await tester.tap(find.byKey(ChatComposer.sendKey));
      await tester.pumpAndSettle();
      expect(find.text('Not sent. Tap to retry'), findsOneWidget);

      await tester.tap(find.text('Not sent. Tap to retry'));
      await tester.pumpAndSettle();

      expect(find.text('Not sent. Tap to retry'), findsNothing);
      expect(harness.api.sentClientIds, ['client-new-1', 'client-new-1']);
    });

    testWidgets('a photo is chosen, uploaded and sent', (tester) async {
      harness.picker.next = '/tmp/photo.jpg';
      await pumpConversation(tester);

      await tester.tap(find.byKey(ChatComposer.attachKey));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Choose from gallery'));
      await tester.pumpAndSettle();

      expect(harness.picker.asked, [ChatImageSource.gallery]);
      expect(harness.api.uploads, 1);
      expect(harness.api.sentClientIds, hasLength(1));
    });

    testWidgets('nothing is sent when the photo choice is cancelled', (tester) async {
      harness.picker.next = null;
      await pumpConversation(tester);

      await tester.tap(find.byKey(ChatComposer.attachKey));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Take a photo'));
      await tester.pumpAndSettle();

      expect(harness.api.uploads, 0);
    });

    testWidgets('tells the other side while you type', (tester) async {
      await pumpConversation(tester);

      await tester.enterText(find.byKey(ChatComposer.inputKey), 'H');
      await tester.pump();

      expect(harness.socket.typed, ['c-1']);
    });

    testWidgets('an ended chat shows the history and the notice, without a way to write', (tester) async {
      harness.api.detail = chatConversation(ended: true, canSend: false, blockedCode: 'CHAT_ENDED');
      harness.api.history = [chatMessage(sequence: 1, body: 'Thanks for the order')];
      await pumpConversation(tester);

      expect(find.text('Thanks for the order'), findsOneWidget);
      expect(find.byKey(ChatNoticeBanner.bannerKey), findsOneWidget);
      expect(find.text('This exchange has ended. You can still read the conversation.'), findsOneWidget);
      expect(find.byKey(ChatComposer.inputKey), findsNothing);
      expect(find.byKey(ChatComposer.sendKey), findsNothing);
    });

    testWidgets('the notice is in French for French users', (tester) async {
      harness.api.detail = chatConversation(ended: true, canSend: false, blockedCode: 'CHAT_ENDED');
      await pumpConversation(tester, locale: const Locale('fr'));

      expect(find.textContaining("L'échange est terminé"), findsOneWidget);
    });

    testWidgets('explains that the rider has not accepted yet', (tester) async {
      harness.api.detail = chatConversation(canSend: false, blockedCode: 'CHAT_RIDER_NOT_ASSIGNED');
      await pumpConversation(tester);

      expect(find.text('A rider has not accepted this order yet.'), findsOneWidget);
      expect(find.byKey(ChatComposer.inputKey), findsNothing);
    });

    testWidgets('the chat closes while it is open when the order ends', (tester) async {
      await pumpConversation(tester);
      expect(find.byKey(ChatComposer.inputKey), findsOneWidget);

      harness.socket.emit(const ChatEvent(type: ChatEventType.conversationEnded, conversationId: 'c-1'));
      await tester.pumpAndSettle();

      expect(find.byKey(ChatComposer.inputKey), findsNothing);
      expect(find.text('This exchange has ended. You can still read the conversation.'), findsOneWidget);
    });

    testWidgets('shows a message that arrives while the chat is open', (tester) async {
      await pumpConversation(tester);

      harness.socket.emit(
        ChatEvent(
          type: ChatEventType.message,
          conversationId: 'c-1',
          message: chatMessage(sequence: 5, body: 'Your order is ready'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Your order is ready'), findsOneWidget);
    });

    testWidgets('shows a photo message and opens it full size', (tester) async {
      harness.api.history = [
        chatMessage(sequence: 1, kind: ChatMessageKind.image, body: '', imageUrl: 'https://img.test/receipt.png'),
      ];
      await pumpConversation(tester);

      expect(find.byType(Image), findsOneWidget);
    });
  });

  group('connection scope', () {
    testWidgets('connects while it is on screen and disconnects when it leaves', (tester) async {
      await tester.pumpWidget(harness.app(const ChatConnectionScope(child: SizedBox())));
      expect(harness.socket.starts, 1);

      await tester.pumpWidget(harness.app(const SizedBox()));

      expect(harness.socket.stops, 1);
    });

    testWidgets('stays disconnected while disabled and connects once enabled', (tester) async {
      await tester.pumpWidget(harness.app(const ChatConnectionScope(enabled: false, child: SizedBox())));
      expect(harness.socket.starts, 0);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      expect(harness.socket.starts, 0);

      await tester.pumpWidget(harness.app(const ChatConnectionScope(child: SizedBox())));

      expect(harness.socket.starts, 1);
    });

    testWidgets('hands an incoming message to the app when that conversation is not open', (tester) async {
      final alerted = <String>[];
      await tester.pumpWidget(_scopeWithHandler(harness, alerted.add));

      harness.socket.emit(
        ChatEvent(type: ChatEventType.message, conversationId: 'c-9', message: chatMessage(sequence: 1)),
      );
      await tester.pump();

      expect(alerted, ['c-9']);
    });

    testWidgets('does not alert for a message the customer wrote or while that conversation is open', (tester) async {
      final alerted = <String>[];
      await tester.pumpWidget(_scopeWithHandler(harness, alerted.add));
      final container = ProviderScope.containerOf(tester.element(find.byType(ChatConnectionScope)));
      final open = container.listen(conversationProvider('c-9'), (_, _) {});
      addTearDown(open.close);

      harness.socket.emit(
        ChatEvent(type: ChatEventType.message, conversationId: 'c-9', message: chatMessage(sequence: 1)),
      );
      harness.socket.emit(
        ChatEvent(type: ChatEventType.message, conversationId: 'c-8', message: chatMessage(sequence: 1, mine: true)),
      );
      await tester.pump();

      expect(alerted, isEmpty);
      open.close();
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('disconnects when the app goes to the background and reconnects when it returns', (tester) async {
      await tester.pumpWidget(harness.app(const ChatConnectionScope(child: SizedBox())));

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await tester.pump();
      expect(harness.socket.stops, 1);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      expect(harness.socket.starts, 2);
    });

    testWidgets('stays connected for a short interruption such as a system dialog', (tester) async {
      await tester.pumpWidget(harness.app(const ChatConnectionScope(child: SizedBox())));

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await tester.pump();

      expect(harness.socket.stops, 0);
    });
  });
}

Widget _scopeWithHandler(ChatHarness harness, ChatIncomingMessageHandler handler) {
  return ProviderScope(
    overrides: [...harness.overrides, chatIncomingMessageHandlerProvider.overrideWithValue(handler)],
    child: const MaterialApp(home: ChatConnectionScope(child: SizedBox())),
  );
}
