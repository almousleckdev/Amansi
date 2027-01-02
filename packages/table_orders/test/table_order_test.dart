import 'package:amansi_table_orders/amansi_table_orders.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _order({
  String status = 'PLACED',
  String payment = 'CASH',
  String? paidAt,
  String? cancelReason,
}) => {
  'id': 'o1',
  'reference': 'AMS-1',
  'status': status,
  'payment': payment,
  'total': {'amountMinorUnits': 5000, 'currency': 'XOF'},
  'lines': [
    {
      'productId': 'p1',
      'productName': 'Riz gras',
      'imageUrl': null,
      'options': [
        {'id': 'x', 'name': 'Grand'},
      ],
      'quantity': 2,
      'unitPrice': {'amountMinorUnits': 2500, 'currency': 'XOF'},
      'lineTotal': {'amountMinorUnits': 5000, 'currency': 'XOF'},
    },
  ],
  'placedAt': '2026-12-31T12:00:00Z',
  'paidAt': paidAt,
  'cancelReason': cancelReason,
  'refundable': false,
  'answerDeadline': '2026-12-31T12:15:00Z',
};

void main() {
  test('an order from the server keeps its dishes, its amount and the time left to answer', () {
    final order = TableOrder.fromJson(_order());

    expect(order.dishes.single.options, ['Grand']);
    expect(order.dishCount, 2);
    expect(order.total.amountMinorUnits, 5000);
    expect(order.answerDeadline, DateTime.utc(2026, 12, 31, 12, 15));
  });

  test('cash received later does not change when the order reached the restaurant', () {
    const later = '2026-12-31T13:00:00Z';

    expect(TableOrder.fromJson(_order(paidAt: later)).receivedAt, DateTime.utc(2026, 12, 31, 12));
    expect(TableOrder.fromJson(_order(payment: 'APP', paidAt: later)).receivedAt, DateTime.utc(2026, 12, 31, 13));
  });

  test('an order closed by the clock is told apart from one the customer cancelled', () {
    expect(TableOrder.fromJson(_order(status: 'CANCELLED', cancelReason: 'VENDOR_NO_RESPONSE')).unanswered, isTrue);
    expect(TableOrder.fromJson(_order(status: 'CANCELLED', cancelReason: 'CUSTOMER_REQUEST')).unanswered, isFalse);
  });
}
