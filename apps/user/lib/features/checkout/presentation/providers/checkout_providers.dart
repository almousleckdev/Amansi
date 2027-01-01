import 'package:amansi_network/amansi_network.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/network_providers.dart';
import '../../../addresses/presentation/providers/selected_address_provider.dart';
import '../../../cart/presentation/providers/cart_provider.dart';
import '../../../promotions/application/coupons_worth_trying.dart';
import '../../../promotions/data/customer_coupon_dto.dart';
import '../../../promotions/presentation/providers/customer_coupons_provider.dart';
import '../../data/checkout_quote_dto.dart';
import '../../data/checkout_request_dto.dart';

final checkoutNoteProvider = StateProvider<String>((ref) => '');

final couponChoiceProvider = StateProvider<String?>((ref) => null);

final checkoutRequestIdProvider = Provider<String>((ref) {
  ref.watch(cartProvider);
  return ref.watch(requestIdGeneratorProvider).next();
});

final checkoutQuoteProvider = FutureProvider.autoDispose<CheckoutQuoteDto?>((ref) async {
  final address = await ref.watch(selectedAddressProvider.future);
  final cart = await ref.watch(cartProvider.future);
  if (address == null || cart.isEmpty) return null;
  final repository = ref.watch(checkoutRepositoryProvider);
  Future<CheckoutQuoteDto> quoteWith(String code) =>
      repository.quote(CheckoutRequestDto(address: address, couponCodes: [if (code.isNotEmpty) code]));

  final choice = ref.watch(couponChoiceProvider);
  if (choice != null) return quoteWith(choice);
  final coupons = await ref.watch(_couponsOrNoneProvider.future);
  for (final coupon in couponsWorthTrying(coupons, cart.subtotal.amountMinorUnits)) {
    final quote = await quoteWith(coupon.code);
    if (quote.rejectedCodes.isEmpty) return quote;
  }
  return quoteWith('');
});

final _couponsOrNoneProvider = FutureProvider.autoDispose<List<CustomerCouponDto>>((ref) async {
  try {
    return await ref.watch(customerCouponsProvider.future);
  } on ApiException {
    return const [];
  }
});

final usedCouponProvider = Provider.autoDispose<String>(
  (ref) => ref.watch(couponChoiceProvider) ?? ref.watch(checkoutQuoteProvider).valueOrNull?.couponCode ?? '',
);
