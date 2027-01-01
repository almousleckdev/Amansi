import 'package:amansi_network/amansi_network.dart';
import '../../../../core/providers/network_providers.dart';
import '../../data/order_delivery.dart';

class DeliveryListController extends PagedListController<OrderDelivery> {
  @override
  Future<ApiPage<OrderDelivery>> loadPage(int page) =>
      ref.read(deliveryRepositoryProvider).list(page: page, size: PagedListController.pageSize);

  @override
  Object idOf(OrderDelivery item) => item.id;
}
