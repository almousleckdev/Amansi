import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../cart/presentation/providers/cart_provider.dart';
import '../../../promotions/presentation/providers/active_promotions_provider.dart';
import '../../../promotions/presentation/providers/customer_coupons_provider.dart';
import '../../../promotions/presentation/widgets/coupon_code_field.dart';
import '../../../promotions/presentation/widgets/coupon_code_tile.dart';
import '../../../promotions/presentation/widgets/customer_coupon_card.dart';
import '../providers/checkout_providers.dart';

class CheckoutCouponScreen extends ConsumerWidget {
  const CheckoutCouponScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final used = ref.watch(usedCouponProvider);
    final cart = ref.watch(cartProvider).valueOrNull;
    final held = (ref.watch(customerCouponsProvider).valueOrNull ?? const []).where((coupon) => coupon.isAvailable);
    final locationId = cart?.location?.id;
    final ofRestaurant = locationId == null ? null : ref.watch(locationOffersProvider(locationId)).valueOrNull?.coupons;
    final subtotal = cart?.subtotal.amountMinorUnits ?? 0;

    void choose(String code) {
      ref.read(couponChoiceProvider.notifier).state = code;
      Navigator.of(context).pop();
    }

    return Scaffold(
      backgroundColor: AmansiColors.surface,
      appBar: AmansiAppBar(title: l10n.checkoutCouponTitle),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AmansiSpacing.m),
          children: [
            for (final coupon in held)
              Padding(
                padding: const EdgeInsets.only(bottom: AmansiSpacing.s + AmansiSpacing.xs),
                child: CustomerCouponCard(
                  key: Key('held-${coupon.code}'),
                  coupon: coupon,
                  usable: coupon.coversOrderOf(subtotal),
                  selected: coupon.code == used,
                  onTap: coupon.coversOrderOf(subtotal) ? () => choose(coupon.code) : null,
                ),
              ),
            CouponCodeField(initialCode: held.any((coupon) => coupon.code == used) ? '' : used, onApply: choose),
            if (used.isNotEmpty) ...[
              const SizedBox(height: AmansiSpacing.s),
              Center(
                child: AmansiTextButton(
                  label: l10n.checkoutCouponRemove,
                  color: AmansiColors.danger,
                  onPressed: () => choose(''),
                ),
              ),
            ],
            if (ofRestaurant != null && ofRestaurant.isNotEmpty) ...[
              const SizedBox(height: AmansiSpacing.m),
              Text(
                l10n.checkoutAvailableCodes,
                style: const TextStyle(color: AmansiColors.textMuted, fontSize: 14, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: AmansiSpacing.s),
              for (final coupon in ofRestaurant) CouponCodeTile(coupon: coupon, onUse: () => choose(coupon.code)),
            ],
          ],
        ),
      ),
    );
  }
}
