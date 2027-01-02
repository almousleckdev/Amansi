import 'package:amansi_network/amansi_network.dart';

import '../../cart/data/cart_repository.dart';
import '../../restaurant/application/past_dish.dart';
import 'reorder_result.dart';

class OrderReorderService {
  OrderReorderService(this._cart);

  final CartRepository _cart;

  Future<ReorderResult> reorder(String locationId, List<PastDish> dishes) async {
    await _cart.clear();
    var added = 0;
    var skipped = 0;
    for (final dish in dishes) {
      try {
        await _cart.addItem(
          locationId: locationId,
          productId: dish.productId,
          optionIds: dish.optionIds,
          quantity: dish.quantity,
        );
        added++;
      } on ApiException {
        skipped++;
      }
    }
    return ReorderResult(added: added, skipped: skipped);
  }
}
