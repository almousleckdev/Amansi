import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/network_providers.dart';
import '../../data/order_status.dart';
import '../../data/vendor_order.dart';
import 'order_board_provider.dart';

const _limit = 50;

String deliveredTodayCount(List<VendorOrder> delivered) =>
    delivered.length < _limit ? '${delivered.length}' : '$_limit+';

final deliveredTodayProvider = FutureProvider.autoDispose<List<VendorOrder>>((ref) async {
  ref.watch(orderBoardProvider.select((board) => board.valueOrNull?.ready.map((order) => order.id).join()));
  final today = ref.watch(clockProvider)();
  final latest = await ref
      .watch(orderRepositoryProvider)
      .list(statuses: {OrderStatus.delivered}, newestFirst: true, page: 0, size: _limit);
  return [
    for (final order in latest.items)
      if (DateUtils.isSameDay(order.deliveredAt?.toLocal(), today.toLocal())) order,
  ];
});
