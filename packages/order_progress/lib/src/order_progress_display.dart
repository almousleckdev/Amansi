import 'package:flutter/foundation.dart';

import 'order_progress_card.dart';
import 'order_progress_token.dart';

abstract interface class OrderProgressDisplay {
  Stream<OrderProgressToken> get tokens;

  ValueNotifier<String?> get tappedOrder;

  Future<void> start();

  Future<void> show(OrderProgressCard card);

  Future<void> clear();
}
