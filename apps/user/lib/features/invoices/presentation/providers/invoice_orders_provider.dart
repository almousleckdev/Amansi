import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../orders/data/order_status.dart';
import '../../../orders/data/order_dto.dart';
import '../../../../core/providers/network_providers.dart';
import '../../../orders/data/order_page.dart';

final invoiceSourceProvider = FutureProvider.autoDispose<OrderPage>((ref) {
  return ref.watch(orderRepositoryProvider).list(size: 50, includeRemoved: true);
});

final invoiceOrdersProvider = FutureProvider.autoDispose<List<OrderDto>>((ref) async {
  final page = await ref.watch(invoiceSourceProvider.future);
  return [
    for (final order in page.items)
      if (order.status == OrderStatus.delivered) order,
  ];
});
