import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';

import '../table_dish.dart';
import '../table_order.dart';
import '../table_order_status.dart';
import '../table_payment.dart';

TableOrder testTableOrder(
  String id, {
  TableOrderStatus status = TableOrderStatus.placed,
  TablePayment payment = TablePayment.cash,
  bool paid = false,
  int total = 5500,
  String? reason,
  bool unanswered = false,
  bool refundable = false,
  String? orderedBy,
  String? paidBy,
  required DateTime placedAt,
}) {
  MoneyDto cfa(int amount) => MoneyDto(amountMinorUnits: amount, currency: 'XOF');
  const wait = Duration(minutes: 15);
  return TableOrder(
    id: id,
    reference: 'AMS-7K2Q$id',
    status: status,
    payment: payment,
    total: cfa(total),
    dishes: [
      TableDish(
        productId: 'p-1',
        name: 'Riz au gras',
        options: const ['Sauce à part'],
        optionIds: const ['o-1'],
        quantity: 1,
        unitPrice: cfa(total),
        total: cfa(total),
      ),
    ],
    placedAt: placedAt,
    paidAt: paid ? placedAt : null,
    acceptedAt: status.isInKitchen || status == TableOrderStatus.served ? placedAt : null,
    servedAt: status == TableOrderStatus.served ? placedAt.add(wait) : null,
    unanswered: unanswered,
    reason: reason,
    refundable: refundable,
    orderedBy: orderedBy,
    paidBy: paidBy,
    paymentDeadline: status == TableOrderStatus.pendingPayment ? placedAt.add(wait) : null,
    answerDeadline: status == TableOrderStatus.placed ? placedAt.add(wait) : null,
  );
}
