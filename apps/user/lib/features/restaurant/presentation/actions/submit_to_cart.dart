import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../widgets/item_submit.dart';
import 'add_to_cart.dart';

ItemSubmit submitToCart(WidgetRef ref, {required String locationId, required String productId}) =>
    (context, selection) => addToCart(
      context,
      ref,
      locationId: locationId,
      productId: productId,
      optionIds: selection.selectedOptionIds,
      quantity: selection.quantity,
    );
