import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'order_history.dart';
import 'order_history_controller.dart';

final orderHistoryProvider = AsyncNotifierProvider.autoDispose<OrderHistoryController, OrderHistory>(
  OrderHistoryController.new,
);
