import 'package:amansi_chat/amansi_chat.dart';
import 'package:amansi_chat/src/ui/chat_avatar.dart';
import 'package:amansi_chat/src/ui/chat_message_list.dart';
import 'package:amansi_chat/testing.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/chat_harness.dart';

void main() {
  const mine = 'https://img.test/me.png';
  const theirs = 'https://img.test/restaurant.png';

  Future<List<String?>> avatarsOf(WidgetTester tester, List<ChatMessage> messages, {String? self = mine}) async {
    final harness = ChatHarness();
    harness.api.detail = chatConversation(avatarUrl: theirs);
    harness.api.history = messages;
    harness.extra = [chatSelfAvatarUrlProvider.overrideWithValue(self)];
    await tester.pumpWidget(harness.app(const ChatConversationScreen(conversationId: 'c-1')));
    await tester.pumpAndSettle();
    final avatars = find.descendant(of: find.byKey(ChatMessageList.listKey), matching: find.byType(ChatAvatar));
    return tester.widgetList<ChatAvatar>(avatars).map((avatar) => avatar.counterpart.avatarUrl).toList();
  }

  testWidgets('each side has its own picture beside its messages', (tester) async {
    final avatars = await avatarsOf(tester, [
      chatMessage(sequence: 1, body: 'Bonjour'),
      chatMessage(sequence: 2, body: 'Merci', mine: true),
    ]);

    expect(avatars, unorderedEquals([mine, theirs]));
    Finder picture(String url) => find.descendant(
      of: find.byKey(ChatMessageList.listKey),
      matching: find.byWidgetPredicate((widget) => widget is ChatAvatar && widget.counterpart.avatarUrl == url),
    );
    expect(tester.getCenter(picture(theirs)).dx, lessThan(tester.getCenter(find.text('Bonjour')).dx));
    expect(tester.getCenter(picture(mine)).dx, greaterThan(tester.getCenter(find.text('Merci')).dx));
  });

  testWidgets('several messages in a row show the picture once', (tester) async {
    final avatars = await avatarsOf(tester, [
      chatMessage(sequence: 1, body: 'one'),
      chatMessage(sequence: 2, body: 'two'),
      chatMessage(sequence: 3, body: 'three'),
    ]);

    expect(avatars, [theirs]);
  });

  testWidgets('without a picture the placeholder is shown', (tester) async {
    final avatars = await avatarsOf(tester, [chatMessage(sequence: 1, mine: true)], self: null);

    expect(avatars, [null]);
    expect(tester.takeException(), isNull);
  });
}
