import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/network_providers.dart';
import '../../data/vendor_order.dart';
import 'order_board_provider.dart';

final orderProvider = FutureProvider.autoDispose.family<VendorOrder, String>((ref, orderId) {
  final open = ref.watch(orderBoardProvider.select((board) => board.valueOrNull?.find(orderId)));
  return open ?? ref.watch(orderRepositoryProvider).fetch(orderId);
});
