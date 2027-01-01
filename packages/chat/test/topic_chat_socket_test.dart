import 'dart:convert';

import 'package:amansi_chat/amansi_chat.dart';
import 'package:amansi_realtime/testing.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late FakeTopicConnection topic;
  late TopicChatSocket socket;

  setUp(() {
    topic = FakeTopicConnection();
    socket = TopicChatSocket(topic: topic, selfRole: ChatRole.customer);
  });

  test('says who is typing to the right conversation', () {
    socket.typing('c-1');

    expect(topic.sent, ['/app/chat/conversations/c-1/typing']);
  });

  test('passes on the events and ignores what it cannot read', () async {
    final received = <ChatEvent>[];
    final listening = socket.events.listen(received.add);

    topic.receive('not json');
    topic.receive(jsonEncode({'type': 'SOMETHING_NEW', 'conversationId': 'c-1'}));
    topic.receive(jsonEncode({'type': 'TYPING', 'conversationId': 'c-1', 'role': 'VENDOR'}));
    await pumpEventQueue();

    expect(received.map((event) => event.conversationId), ['c-1']);
    await listening.cancel();
  });

  test('starts, stops and reports the connection', () async {
    final states = <bool>[];
    final listening = socket.connection.listen(states.add);

    await socket.start();
    topic.setConnected(true);
    await socket.stop();
    await pumpEventQueue();

    expect((topic.starts, topic.stops), (1, 1));
    expect(states, [true, false]);
    await listening.cancel();
  });
}
