import 'package:amansi_network/amansi_network.dart';

import '../../../../core/providers/network_providers.dart';
import '../../data/restaurant_customer.dart';

class CustomerListController extends PagedListController<RestaurantCustomer> {
  CustomerListController({required this.regularsOnly});

  final bool regularsOnly;

  @override
  Future<ApiPage<RestaurantCustomer>> loadPage(int page) => ref
      .read(customerRepositoryProvider)
      .list(regularsOnly: regularsOnly, page: page, size: PagedListController.pageSize);

  @override
  Object idOf(RestaurantCustomer item) => item.id;
}
