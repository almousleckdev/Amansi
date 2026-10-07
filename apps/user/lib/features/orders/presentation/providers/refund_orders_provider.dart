import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../payment/data/payment_status.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/providers/network_providers.dart';
import '../../data/order_dto.dart';
import 'order_history_provider.dart';

final refundOrdersProvider = FutureProvider.autoDispose<List<OrderDto>>((ref) async {
  final page = await ref.watch(orderHistoryProvider.future);
  return [
    for (final order in page.items)
      if (order.status.isClosed && order.paidAt != null) order,
  ];
});

final refundStatusProvider = FutureProvider.autoDispose.family<PaymentStatus?, String>((ref, orderId) async {
  try {
    return (await ref.watch(paymentRepositoryProvider).status(orderId)).status;
  } on ApiException {
    return null;
  }
});
