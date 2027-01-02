import 'package:amansi_network/amansi_network.dart';

import 'customer_details.dart';
import 'restaurant_customer.dart';

abstract interface class CustomerRepository {
  Future<ApiPage<RestaurantCustomer>> list({required bool regularsOnly, required int page, required int size});

  Future<CustomerDetails> details(String customerId);
}
