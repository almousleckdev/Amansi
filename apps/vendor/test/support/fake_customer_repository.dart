import 'package:amansi_network/amansi_network.dart';
import 'package:vendor_app/features/customers/data/customer_card.dart';
import 'package:vendor_app/features/customers/data/customer_details.dart';
import 'package:vendor_app/features/customers/data/customer_repository.dart';
import 'package:vendor_app/features/customers/data/restaurant_customer.dart';

class FakeCustomerRepository implements CustomerRepository {
  List<RestaurantCustomer> regulars = [];
  List<RestaurantCustomer> others = [];
  CustomerDetails customerDetails = CustomerDetails(
    deliveries: 8,
    tableVisits: 6,
    lastVisitAt: DateTime.utc(2027, 1, 1, 12),
    missedBookings: 1,
    giftReady: false,
    favouriteDish: 'Riz au gras',
    card: const CustomerCard(visits: 7, visitsNeeded: 10),
  );

  @override
  Future<ApiPage<RestaurantCustomer>> list({required bool regularsOnly, required int page, required int size}) async {
    final found = regularsOnly ? regulars : [...regulars, ...others];
    return ApiPage(items: found.skip(page * size).take(size).toList(), page: page, size: size, total: found.length);
  }

  @override
  Future<CustomerDetails> details(String customerId) async => customerDetails;
}
