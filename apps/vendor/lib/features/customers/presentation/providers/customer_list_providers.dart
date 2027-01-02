import 'package:amansi_network/amansi_network.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/restaurant_customer.dart';
import 'customer_list_controller.dart';

final customerListProviders = {
  for (final regularsOnly in [true, false])
    regularsOnly: AsyncNotifierProvider.autoDispose<CustomerListController, PagedList<RestaurantCustomer>>(
      () => CustomerListController(regularsOnly: regularsOnly),
    ),
};
