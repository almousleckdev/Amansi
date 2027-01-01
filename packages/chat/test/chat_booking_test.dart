import 'package:amansi_chat/amansi_chat.dart';
import 'package:amansi_chat/src/ui/chat_composer.dart';
import 'package:amansi_chat/testing.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/chat_harness.dart';

void main() {
  late ChatHarness harness;

  ChatBooking booking({List<int> tables = const [6]}) =>
      ChatBooking(id: 'b-1', startsAt: DateTime.utc(2026, 10, 10, 20), partySize: 2, tables: tables);

  setUp(() {
    harness = ChatHarness();
    harness.extra = [chatBookingPageProvider.overrideWithValue((id) => Text('page of $id'))];
    harness.api.detail = chatConversation(booking: booking());
    harness.api.history = [chatMessage(sequence: 1, body: 'Bonsoir')];
  });

  Future<void> open(WidgetTester tester, {ChatRole self = ChatRole.customer}) async {
    await tester.pumpWidget(
      harness.app(
        ProviderScope(
          overrides: [chatSelfRoleProvider.overrideWithValue(self)],
          child: const ChatConversationScreen(conversationId: 'c-1'),
        ),
        locale: const Locale('fr'),
      ),
    );
    await tester.pumpAndSettle();
  }

  test('reads the booking of a conversation and leaves it out when there is none', () {
    final json = {
      'id': 'c-1',
      'kind': 'RESTAURANT',
      'status': 'ACTIVE',
      'canSend': true,
      'counterpart': {'role': 'VENDOR', 'displayName': 'Le Jardin', 'online': false},
      'booking': {
        'id': 'b-1',
        'startsAt': '2026-10-10T20:00:00Z',
        'partySize': 2,
        'accepted': true,
        'tables': [6, 7],
      },
    };

    expect(ChatConversation.fromJson(json).booking!.tables, [6, 7]);
    expect(ChatConversation.fromJson({...json, 'booking': null}).booking, isNull);
  });

  test('knows the note of a table change and never sends one under a wrong name', () {
    expect(ChatMessageKind.parse('TABLE_CHANGED'), ChatMessageKind.tableChanged);
    expect(ChatMessageKind.parse('SOMETHING_NEW'), ChatMessageKind.text);
    expect(ChatMessageKind.values.map((kind) => kind.apiValue), ['TEXT', 'IMAGE', 'VOICE', 'CALL', 'TABLE_CHANGED']);
  });

  testWidgets('the booking stands above the messages and opens', (tester) async {
    await open(tester);

    expect(find.text('Samedi à 20:00'), findsOneWidget);
    expect(find.text('2 personnes, table 6'), findsOneWidget);

    await tester.tap(find.byType(ChatBookingCard));
    await tester.pumpAndSettle();
    expect(find.text('page of b-1'), findsOneWidget);
  });

  testWidgets('a table change is a note, and the booking above follows', (tester) async {
    await open(tester);
    harness.api.detail = chatConversation(booking: booking(tables: const [8]));

    harness.socket.emit(
      ChatEvent(
        type: ChatEventType.message,
        conversationId: 'c-1',
        message: chatMessage(sequence: 2, kind: ChatMessageKind.tableChanged, body: '8'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Votre nouvelle table : 8'), findsOneWidget);
    expect(find.text('2 personnes, table 8'), findsOneWidget);
  });

  testWidgets('the restaurant prepares a ready answer before sending it', (tester) async {
    await open(tester, self: ChatRole.vendor);

    await tester.tap(find.text('Votre table est prête.'));
    await tester.pumpAndSettle();
    expect(harness.api.sentClientIds, isEmpty);

    await tester.tap(find.byKey(ChatComposer.sendKey));
    await tester.pumpAndSettle();
    expect(harness.api.sentClientIds, hasLength(1));
  });

  testWidgets('a customer and a chat without booking have no ready answers', (tester) async {
    await open(tester);
    expect(find.text('Votre table est prête.'), findsNothing);
  });

  testWidgets('the list tells the new table', (tester) async {
    harness.api.list = [
      chatConversation(
        last: chatMessage(sequence: 2, kind: ChatMessageKind.tableChanged, body: '8', mine: true),
      ),
    ];
    await tester.pumpWidget(harness.app(const ChatListScreen(), locale: const Locale('fr')));
    await tester.pumpAndSettle();

    expect(find.text('Nouvelle table donnée : 8'), findsOneWidget);
  });
}
