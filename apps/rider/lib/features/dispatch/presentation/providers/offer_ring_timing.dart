import 'package:flutter/foundation.dart';

class OfferRingTiming {
  const OfferRingTiming._();

  static const _androidRepeat = Duration(seconds: 9);
  static const _iosRingLength = Duration(seconds: 27);

  static Duration get raiseAgainAfter => defaultTargetPlatform == TargetPlatform.iOS ? _iosRingLength : _androidRepeat;
}
