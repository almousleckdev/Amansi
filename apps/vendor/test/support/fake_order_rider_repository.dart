import 'package:amansi_network/amansi_network.dart';
import 'package:vendor_app/features/rider_tracking/data/order_rider.dart';
import 'package:vendor_app/features/rider_tracking/data/order_rider_repository.dart';

class FakeOrderRiderRepository implements OrderRiderRepository {
  OrderRider? rider;
  ApiException? failure;
  int lookups = 0;

  @override
  Future<OrderRider?> find(String orderId) async {
    lookups++;
    if (failure case final failure?) throw failure;
    return rider;
  }
}
