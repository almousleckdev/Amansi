import 'dart:async';

import 'package:amansi_network/amansi_network.dart';
import 'package:amansi_push/amansi_push.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/return_to_first_screen.dart';
import '../../app/vendor_tab.dart';
import '../../app/vendor_tab_provider.dart';
import '../../features/orders/presentation/open_order_details.dart';
import '../../features/orders/presentation/providers/order_board_provider.dart';
import '../providers/network_providers.dart';

class VendorPushReactions {
  const VendorPushReactions({required this.context, required this.ref});

  static const _aboutOrders = {RingStyle.newOrderType, 'ORDER_CANCELLED_BY_CUSTOMER'};

  final BuildContext context;
  final WidgetRef ref;

  bool shouldDisplay(PushTap push) => push.type != RingStyle.newOrderType;

  void onArrival(PushTap push) {
    if (_aboutOrders.contains(push.type)) unawaited(ref.read(orderBoardProvider.notifier).refresh());
  }

  void onTap(PushTap push) {
    if (!context.mounted || !_aboutOrders.contains(push.type)) return;
    onArrival(push);
    returnToFirstScreen(context);
    ref.read(vendorTabProvider.notifier).state = VendorTab.orders;
    if (push.orderId case final orderId?) unawaited(_open(orderId));
  }

  Future<void> _open(String orderId) async {
    try {
      final order = await ref.read(orderRepositoryProvider).fetch(orderId);
      if (context.mounted) openOrderDetails(context, order);
    } on ApiException {
      return;
    }
  }
}
