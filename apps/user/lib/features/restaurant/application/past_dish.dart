import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:amansi_table_orders/amansi_table_orders.dart';

import '../../orders/data/order_line_dto.dart';

class PastDish {
  const PastDish({required this.productId, required this.name, required this.optionIds, required this.quantity});

  static List<PastDish> ofBooking(List<BookingItemDto> items) => [
    for (final item in items)
      PastDish(productId: item.productId, name: item.productName, optionIds: item.optionIds, quantity: item.quantity),
  ];

  static List<PastDish> ofOrder(List<OrderLineDto> lines) => [
    for (final line in lines)
      PastDish(productId: line.productId, name: line.productName, optionIds: line.optionIds, quantity: line.quantity),
  ];

  static List<PastDish> ofTable(Iterable<TableDish> dishes) => [
    for (final dish in dishes)
      PastDish(productId: dish.productId, name: dish.name, optionIds: dish.optionIds, quantity: dish.quantity),
  ];

  final String productId;
  final String name;
  final List<String> optionIds;
  final int quantity;
}
