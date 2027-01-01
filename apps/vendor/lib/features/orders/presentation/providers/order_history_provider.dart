import 'package:amansi_network/amansi_network.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/vendor_order.dart';
import 'order_history_controller.dart';

final orderHistoryProvider = AsyncNotifierProvider.autoDispose<OrderHistoryController, PagedList<VendorOrder>>(
  OrderHistoryController.new,
);
