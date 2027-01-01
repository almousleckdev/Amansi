import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:amansi_table_orders/amansi_table_orders.dart';

import '../../restaurant/application/draft_dish.dart';

class TableOrderRequest {
  const TableOrderRequest({required this.payment, required this.dishes, required this.total, required this.requestId});

  final TablePayment payment;
  final List<DraftDish> dishes;
  final MoneyDto total;
  final String requestId;

  Map<String, dynamic> toJson() => {
    'payment': payment.apiValue,
    'lines': [
      for (final dish in dishes) {'productId': dish.productId, 'optionIds': dish.optionIds, 'quantity': dish.quantity},
    ],
    'expectedTotal': total.toJson(),
    'requestId': requestId,
  };
}
