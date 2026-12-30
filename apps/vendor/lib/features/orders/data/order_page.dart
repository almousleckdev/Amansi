import 'vendor_order.dart';

class OrderPage {
  const OrderPage({required this.items, required this.page, required this.size, required this.total});

  factory OrderPage.fromJson(Map<String, dynamic> json) => OrderPage(
    items: [for (final order in json['items'] as List<dynamic>) VendorOrder.fromJson(order as Map<String, dynamic>)],
    page: (json['page'] as num).toInt(),
    size: (json['size'] as num).toInt(),
    total: (json['total'] as num).toInt(),
  );

  final List<VendorOrder> items;
  final int page;
  final int size;
  final int total;

  bool get hasMore => (page + 1) * size < total;
}
