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
  static const iosSound = 'offer_ring.caf';
  static const _iosSoundLength = Duration(seconds: 27);

  static RingStyle of(String alertType) => alertType == newOrderType ? order : offer;

  final String channelId;
  final String channelName;
  final String androidSound;
  final Duration androidRepeat;
  final bool insists;

  Duration get raiseAgainAfter => defaultTargetPlatform == TargetPlatform.iOS ? _iosSoundLength : androidRepeat;
}
