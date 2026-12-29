import 'package:amansi_network/amansi_network.dart';

import '../../cart/data/cart_repository.dart';
import '../data/order_dto.dart';
import 'reorder_result.dart';

class OrderReorderService {
  OrderReorderService(this._cart);

  final CartRepository _cart;

  Future<ReorderResult> reorder(OrderDto order) async {
    await _cart.clear();
    var added = 0;
    var skipped = 0;
    for (final line in order.lines) {
      try {
        await _cart.addItem(
          locationId: order.location.id,
          productId: line.productId,
          optionIds: line.optionIds,
          quantity: line.quantity,
        );
        added++;
      } on ApiException {
        skipped++;
      }
    }
    return ReorderResult(added: added, skipped: skipped);
  }
}
