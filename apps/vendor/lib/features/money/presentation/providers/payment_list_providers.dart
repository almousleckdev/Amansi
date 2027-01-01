import 'package:amansi_network/amansi_network.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/order_payment.dart';
import '../../data/payment_filter.dart';
import '../../data/period_choice.dart';
import 'payment_list_controller.dart';

final paymentListProviders = {
  for (final choice in PeriodChoice.values)
    for (final filter in PaymentFilter.values)
      (choice, filter): AsyncNotifierProvider.autoDispose<PaymentListController, PagedList<OrderPayment>>(
        () => PaymentListController(choice, filter),
      ),
};
