import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/network_providers.dart';
import '../../../addresses/presentation/providers/selected_address_provider.dart';
import '../../../cart/presentation/providers/cart_provider.dart';
import '../../data/checkout_dto.dart';

final checkoutNoteProvider = StateProvider<String>((ref) => '');

final checkoutQuoteProvider = FutureProvider.autoDispose<CheckoutQuoteDto?>((ref) async {
  final address = await ref.watch(selectedAddressProvider.future);
  final cart = await ref.watch(cartProvider.future);
  if (address == null || cart.isEmpty) return null;
  return ref.watch(checkoutRepositoryProvider).quote(CheckoutRequestDto(address: address));
});
