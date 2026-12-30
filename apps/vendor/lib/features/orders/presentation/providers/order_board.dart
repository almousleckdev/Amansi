import '../../data/order_status.dart';
import '../../data/vendor_order.dart';

class OrderBoard {
  const OrderBoard({required this.orders, this.upToDate = true});

  final List<VendorOrder> orders;
  final bool upToDate;

  List<VendorOrder> get waiting => _sorted({OrderStatus.placed}, (order) => order.receivedAt);

  List<VendorOrder> get kitchen =>
      _sorted({OrderStatus.accepted, OrderStatus.preparing}, (order) => order.expectedReadyAt ?? order.receivedAt);

  List<VendorOrder> get ready => _sorted({OrderStatus.readyForPickup}, (order) => order.readyAt ?? order.receivedAt);

  bool get hasSeveralLocations => {for (final order in orders) order.locationName}.length > 1;

  VendorOrder? find(String orderId) => orders.where((order) => order.id == orderId).firstOrNull;

  OrderBoard outdated() => OrderBoard(orders: orders, upToDate: false);

  OrderBoard withAnswered(VendorOrder answered) => OrderBoard(
    orders: [
      for (final order in orders)
        if (order.id != answered.id) order,
      if (answered.status.isOpen) answered,
    ],
    upToDate: upToDate,
  );

  List<VendorOrder> _sorted(Set<OrderStatus> statuses, DateTime Function(VendorOrder order) by) =>
      orders.where((order) => statuses.contains(order.status)).toList()..sort((a, b) => by(a).compareTo(by(b)));
}
