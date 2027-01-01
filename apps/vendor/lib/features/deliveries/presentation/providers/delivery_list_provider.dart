import 'package:amansi_network/amansi_network.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/order_delivery.dart';
import 'delivery_list_controller.dart';

final deliveryListProvider = AsyncNotifierProvider.autoDispose<DeliveryListController, PagedList<OrderDelivery>>(
  DeliveryListController.new,
);
