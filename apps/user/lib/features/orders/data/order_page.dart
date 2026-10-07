import 'order_dto.dart';

class OrderPage {
  const OrderPage({required this.items, required this.page, required this.size, required this.total});

  final List<OrderDto> items;
  final int page;
  final int size;
  final int total;

  bool get hasMore => (page + 1) * size < total;
}
