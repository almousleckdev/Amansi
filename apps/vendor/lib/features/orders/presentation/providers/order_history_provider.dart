import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/state/paged_list.dart';
import '../../data/vendor_order.dart';
import 'order_history_controller.dart';

final orderHistoryProvider = AsyncNotifierProvider.autoDispose<OrderHistoryController, PagedList<VendorOrder>>(
  OrderHistoryController.new,
);
