import 'package:flutter/foundation.dart';

class RingStyle {
  const RingStyle._({
    required this.channelId,
    required this.channelName,
    required this.androidSound,
    required this.androidRepeat,
    required this.insists,
  });

  static const offer = RingStyle._(
    channelId: 'amansi_offers',
    channelName: 'Nouvelles livraisons',
    androidSound: 'offer_ring',
    androidRepeat: Duration(seconds: 9),
    insists: true,
  );

  static const order = RingStyle._(
    channelId: 'naddina_orders',
    channelName: 'Nouvelles commandes',
    androidSound: 'order_ring',
    androidRepeat: Duration(seconds: 27),
    insists: false,
  );

  static const newOrderType = 'NEW_ORDER';
  static const newTableOrderType = 'NEW_TABLE_ORDER';
  static const waiterCallType = 'TABLE_WAITER_CALLED';
  static const iosSound = 'offer_ring.caf';
  static const _iosSoundLength = Duration(seconds: 27);

  static bool isNewOrder(String alertType) => alertType == newOrderType || alertType == newTableOrderType;

  static RingStyle of(String alertType) => isNewOrder(alertType) || alertType == waiterCallType ? order : offer;

  final String channelId;
  final String channelName;
  final String androidSound;
  final Duration androidRepeat;
  final bool insists;

  Duration get raiseAgainAfter => defaultTargetPlatform == TargetPlatform.iOS ? _iosSoundLength : androidRepeat;
}
