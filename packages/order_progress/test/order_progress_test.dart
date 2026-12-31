import 'package:amansi_order_progress/amansi_order_progress.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final messenger = TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;
  const channel = NativeOrderProgressDisplay.channel;
  const push = {
    'type': 'ORDER_PROGRESS',
    'orderId': 'order-1',
    'stage': 'COOKING',
    'percent': '20',
    'headline': 'Le chef de Chez Awa cuisine',
    'updatedAt': '1000',
  };

  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  Future<void> receive(String method, Map<String, Object?> content) => messenger.handlePlatformMessage(
    channel.name,
    channel.codec.encodeMethodCall(MethodCall(method, content)),
    (_) {},
  );

  test('a progress push becomes a card', () {
    final card = OrderProgressCard.ofPush(push)!;

    expect(card.toMap(), {
      'subject': 'ORDER',
      'id': 'order-1',
      'stage': 'COOKING',
      'percent': 20,
      'headline': 'Le chef de Chez Awa cuisine',
      'detail': null,
      'countdownTo': null,
      'shownUntil': null,
      'updatedAt': 1000,
      'sounds': false,
    });
  });

  test('a booking push carries its countdown and its sound', () {
    final card = OrderProgressCard.ofPush({
      'type': 'BOOKING_PROGRESS',
      'bookingId': 'booking-1',
      'stage': 'TIME_TO_LEAVE',
      'percent': '0',
      'headline': "C'est l'heure de partir",
      'countdownTo': '5000',
      'shownUntil': '9000',
      'sound': 'true',
      'updatedAt': '1000',
    })!;

    expect(card.target, (subject: ProgressSubject.booking, id: 'booking-1'));
    expect((card.countdownTo, card.shownUntil, card.sounds), (5000, 9000, true));
  });

  test('another push or an incomplete one shows nothing', () {
    expect(OrderProgressCard.ofPush({...push, 'type': 'CHAT_MESSAGE'}), isNull);
    expect(OrderProgressCard.ofPush({...push}..remove('headline')), isNull);
    expect(OrderProgressCard.ofPush({...push, 'updatedAt': 'soon'}), isNull);
  });

  test('the phone receives the card and the clear', () async {
    final calls = <MethodCall>[];
    messenger.setMockMethodCallHandler(channel, (call) async => calls.add(call));
    final display = NativeOrderProgressDisplay();

    await display.show(OrderProgressCard.ofPush(push)!);
    await display.clear();

    expect(calls.map((call) => call.method), ['show', 'clear']);
    expect((calls.first.arguments as Map)['id'], 'order-1');
  });

  test('a phone that refuses never breaks the app', () async {
    messenger.setMockMethodCallHandler(channel, (_) async => throw PlatformException(code: 'refused'));
    await NativeOrderProgressDisplay().start();

    messenger.setMockMethodCallHandler(channel, null);
    await NativeOrderProgressDisplay().start();
  });

  test('tokens and taps come back from the phone', () async {
    final display = NativeOrderProgressDisplay();
    final tokens = <OrderProgressToken>[];
    display.tokens.listen(tokens.add);

    await receive('token', {'token': 'aa'});
    await receive('token', {'token': 'bb', 'subject': 'ORDER', 'id': 'order-1'});
    await receive('tap', {'subject': 'BOOKING', 'id': 'booking-1'});

    expect(tokens.map((token) => (token.value, token.target?.id)), [('aa', null), ('bb', 'order-1')]);
    expect(display.tapped.value, (subject: ProgressSubject.booking, id: 'booking-1'));
  });
}
