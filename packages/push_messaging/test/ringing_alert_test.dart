import 'package:amansi_push/amansi_push.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const data = {
    'type': 'NEW_DELIVERY_OFFER',
    'title': 'Nouvelle livraison',
    'body': 'Répondez vite.',
    'ringSeconds': '28',
  };

  test('reads the text and the ringing time of an offer sent as data only', () {
    final offer = PushTap.fromData(data);

    expect(offer.title, 'Nouvelle livraison');
    expect(offer.body, 'Répondez vite.');
    expect(offer.ringFor, const Duration(seconds: 28));
    expect(offer.rings, isTrue);
  });

  test('other messages do not ring', () {
    expect(PushTap.fromData(const {'type': 'EARNING_ADDED'}).rings, isFalse);
    expect(PushTap.fromData(const {'type': 'X', 'ringSeconds': 'soon'}).rings, isFalse);
  });

  test('an offer repeats its ring as loudly as a call and stops when the offer ends', () {
    final android = AlertDetails.of(PushTap.fromData(data)).android!;

    expect(android.channelId, 'amansi_offers');
    expect(android.importance, Importance.max);
    expect(android.audioAttributesUsage, AudioAttributesUsage.notificationRingtone);
    expect(android.additionalFlags, [4]);
    expect(android.timeoutAfter, 28000);
    expect(android.visibility, NotificationVisibility.public);
  });

  test('an offer keeps ringing when the rider swipes or taps it', () {
    final android = AlertDetails.of(PushTap.fromData(data)).android!;

    expect(android.ongoing, isTrue);
    expect(android.autoCancel, isFalse);
  });

  test('an offer plays the ring on an iPhone with the app open', () {
    final ios = AlertDetails.of(PushTap.fromData(data)).iOS!;

    expect(ios.sound, 'offer_ring.caf');
    expect(ios.interruptionLevel, InterruptionLevel.timeSensitive);
  });

  test('other messages keep the normal channel', () {
    expect(AlertDetails.of(const PushTap(type: 'EARNING_ADDED')).android!.channelId, 'amansi_alerts');
  });

  group('a new order', () {
    final order = PushTap.fromData(const {
      'type': 'NEW_ORDER',
      'title': 'Nouvelle commande',
      'orderId': 'order-1',
      'ringSeconds': '900',
    });

    test('rings on its own channel, plays the long sound once and stays until it can no longer be answered', () {
      final android = AlertDetails.of(order).android!;

      expect(android.channelId, 'naddina_orders');
      expect(android.importance, Importance.max);
      expect(android.audioAttributesUsage, AudioAttributesUsage.notificationRingtone);
      expect(android.additionalFlags, isNull);
      expect(android.timeoutAfter, 900000);
    });

    test('can be swiped away, because the server rings again', () {
      final android = AlertDetails.of(order).android!;

      expect(android.ongoing, isFalse);
      expect(android.autoCancel, isTrue);
    });
  });

  test('a table that calls the waiter rings like an order', () {
    final call = PushTap.fromData(const {'type': 'TABLE_WAITER_CALLED', 'visitId': 'visit-1', 'ringSeconds': '60'});

    expect(AlertDetails.of(call).android!.channelId, 'naddina_orders');
    expect(RingStyle.isNewOrder(call.type), isFalse);
  });

  testWidgets('the sound is raised again when it has ended', (tester) async {
    expect(RingStyle.offer.raiseAgainAfter, const Duration(seconds: 9));
    expect(RingStyle.order.raiseAgainAfter, const Duration(seconds: 27));
  });

  testWidgets('an iPhone plays the same 27 seconds for both', (tester) async {
    expect(RingStyle.offer.raiseAgainAfter, const Duration(seconds: 27));
    expect(RingStyle.order.raiseAgainAfter, const Duration(seconds: 27));
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
}
