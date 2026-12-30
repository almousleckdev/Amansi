import '../../../../core/providers/network_providers.dart';
import '../../../../core/state/api_page.dart';
import '../../../../core/state/paged_list_controller.dart';
import '../../data/order_status.dart';
import '../../data/vendor_order.dart';

class OrderHistoryController extends PagedListController<VendorOrder> {
  @override
  Future<ApiPage<VendorOrder>> loadPage(int page) => ref
      .read(orderRepositoryProvider)
      .list(statuses: OrderStatus.closed, newestFirst: true, page: page, size: PagedListController.pageSize);

  @override
  Object idOf(VendorOrder item) => item.id;
}
