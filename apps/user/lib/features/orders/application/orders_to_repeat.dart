import '../data/order_dto.dart';
import '../data/order_status.dart';

const _mostRestaurants = 3;

List<OrderDto> ordersToRepeat(List<OrderDto> history, Set<String> openLocationIds) {
  final latest = <String, OrderDto>{};
  for (final order in history) {
    if (order.status != OrderStatus.delivered || !openLocationIds.contains(order.location.id)) continue;
    latest.putIfAbsent(order.location.id, () => order);
  }
  return latest.values.take(_mostRestaurants).toList();
}
