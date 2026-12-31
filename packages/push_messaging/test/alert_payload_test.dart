import 'package:amansi_push/amansi_push.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('an alert survives the trip through the notification payload', () {
    const alert = PushTap(
      type: 'CHAT_MESSAGE',
      notificationId: 'n-1',
      conversationId: 'c-1',
      bookingId: 'b-1',
      title: 't',
      body: 'b',
    );

    final decoded = AlertPayload.decode(AlertPayload.encode(alert));

    expect(decoded?.type, 'CHAT_MESSAGE');
    expect(decoded?.notificationId, 'n-1');
    expect(decoded?.conversationId, 'c-1');
    expect(decoded?.bookingId, 'b-1');
  });

  test('a missing or damaged payload is ignored', () {
    expect(AlertPayload.decode(null), isNull);
    expect(AlertPayload.decode(''), isNull);
    expect(AlertPayload.decode('not json'), isNull);
  });

  test('the in-app chat alert is worded in French and English', () {
    expect(ChatAlertText.title('fr'), 'Nouveau message');
    expect(ChatAlertText.title('en'), 'New message');
    expect(ChatAlertText.body('fr'), contains('message'));
  });
}
