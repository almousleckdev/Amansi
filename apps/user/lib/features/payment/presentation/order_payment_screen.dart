import 'package:flutter/material.dart';

import '../../orders/data/order_dto.dart';
import '../../orders/presentation/providers/active_order_id_provider.dart';
import '../../orders/presentation/screens/order_preparing_screen.dart';
import '../../orders/presentation/widgets/order_details_dialog.dart';
import 'screens/payment_screen.dart';

PaymentScreen orderPaymentScreen(OrderDto order) => PaymentScreen(
  orderId: order.id,
  total: order.total,
  deadline: order.paymentDeadline,
  onShowDetails: (context) => showOrderDetailsDialog(context, order),
  onPaid: (context, ref) {
    ref.invalidate(activeOrderIdProvider);
    Navigator.of(context).pushReplacement(MaterialPageRoute<void>(builder: (_) => OrderPreparingScreen(order: order)));
  },
);
