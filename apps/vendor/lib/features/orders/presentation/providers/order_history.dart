import '../../data/order_page.dart';
import '../../data/vendor_order.dart';

class OrderHistory {
  const OrderHistory({required this.orders, required this.page, required this.hasMore, this.loadingMore = false});

  factory OrderHistory.first(OrderPage page) =>
      OrderHistory(orders: page.items, page: page.page, hasMore: page.hasMore);

  final List<VendorOrder> orders;
  final int page;
  final bool hasMore;
  final bool loadingMore;

  OrderHistory loading(bool loadingMore) =>
      OrderHistory(orders: orders, page: page, hasMore: hasMore, loadingMore: loadingMore);

  OrderHistory followedBy(OrderPage next) {
    final known = {for (final order in orders) order.id};
    return OrderHistory(
      orders: [...orders, ...next.items.where((order) => !known.contains(order.id))],
      page: next.page,
      hasMore: next.hasMore,
    );
  }
}
