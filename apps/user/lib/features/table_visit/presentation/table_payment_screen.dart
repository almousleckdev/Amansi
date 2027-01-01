import 'package:flutter/widgets.dart';
import 'package:amansi_table_orders/amansi_table_orders.dart';

import '../../payment/presentation/screens/payment_screen.dart';
import 'providers/table_visit_provider.dart';

PaymentScreen tablePaymentScreen(String visitId, TableOrder order) => PaymentScreen(
  orderId: order.id,
  total: order.total,
  deadline: order.paymentDeadline,
  onPaid: (context, ref) {
    ref.invalidate(tableVisitProvider(visitId));
    Navigator.of(context).pop();
  },
);
