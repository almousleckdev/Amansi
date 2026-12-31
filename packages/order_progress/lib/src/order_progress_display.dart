import 'package:flutter/foundation.dart';

import 'order_progress_card.dart';
import 'order_progress_token.dart';
import 'progress_target.dart';

abstract interface class OrderProgressDisplay {
  Stream<OrderProgressToken> get tokens;

  ValueNotifier<ProgressTarget?> get tapped;

  Future<void> start();

  Future<void> show(OrderProgressCard card);

  Future<void> clear();
}
