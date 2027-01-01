import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/network_providers.dart';
import '../../../addresses/presentation/providers/selected_address_provider.dart';
import '../../../cart/presentation/providers/cart_provider.dart';
import '../../../orders/data/order_dto.dart';
import '../../data/checkout_quote_dto.dart';
import '../../data/checkout_request_dto.dart';
import '../../../promotions/presentation/providers/customer_coupons_provider.dart';
import 'checkout_providers.dart';

Future<OrderDto> placeOrder(WidgetRef ref, CheckoutQuoteDto quote) async {
  final address = await ref.read(selectedAddressProvider.future);
  if (address == null) throw StateError('A delivery address is required to place an order');
  final code = ref.read(couponChoiceProvider) ?? quote.couponCode ?? '';
  final request = CheckoutRequestDto(
    address: address,
    note: ref.read(checkoutNoteProvider),
    couponCodes: [if (code.isNotEmpty) code],
  );
  final order = await ref
      .read(checkoutRepositoryProvider)
      .placeOrder(request, quote.total, requestId: ref.read(checkoutRequestIdProvider));
  ref.read(checkoutNoteProvider.notifier).state = '';
  ref.read(couponChoiceProvider.notifier).state = null;
  ref.invalidate(customerCouponsProvider);
  ref.invalidate(cartProvider);
  return order;
}
