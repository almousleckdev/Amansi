import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/network_providers.dart';
import '../../../user_auth/presentation/providers/session_provider.dart';
import '../../data/cart_dto.dart';

class CartNotifier extends AsyncNotifier<CartDto> {
  @override
  Future<CartDto> build() async {
    if (!ref.watch(isSignedInProvider)) return CartDto.empty();
    return ref.watch(cartRepositoryProvider).fetch();
  }

  Future<void> addItem({
    required String locationId,
    required String productId,
    required List<String> optionIds,
    required int quantity,
  }) async {
    final cart = await ref
        .read(cartRepositoryProvider)
        .addItem(locationId: locationId, productId: productId, optionIds: optionIds, quantity: quantity);
    state = AsyncData(cart);
  }

  Future<void> changeQuantity(String lineId, int quantity) async {
    state = AsyncData(await ref.read(cartRepositoryProvider).changeQuantity(lineId, quantity));
  }

  Future<void> removeLine(String lineId) async {
    state = AsyncData(await ref.read(cartRepositoryProvider).removeLine(lineId));
  }

  Future<void> clear() async {
    await ref.read(cartRepositoryProvider).clear();
    ref.invalidateSelf();
    await future;
  }
}

final cartProvider = AsyncNotifierProvider<CartNotifier, CartDto>(CartNotifier.new);
