import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../checkout/presentation/providers/checkout_providers.dart';
import '../promotion_label.dart';
import '../providers/active_promotions_provider.dart';
import 'coupon_code_tile.dart';

class PromotionBanners extends ConsumerWidget {
  const PromotionBanners({super.key, required this.locationId});

  final String locationId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final localeName = Localizations.localeOf(context).languageCode;
    final offers = ref.watch(locationOffersProvider(locationId)).valueOrNull;
    if (offers == null || offers.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(AmansiSpacing.m, AmansiSpacing.m, AmansiSpacing.m, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final promotion in offers.promotions)
            Padding(
              key: Key('promotion-${promotion.id}'),
              padding: const EdgeInsets.only(bottom: AmansiSpacing.s),
              child: AmansiOfferStrip(
                title: describePromotion(l10n, promotion, localeName),
                detail: describePromotionCondition(l10n, promotion, localeName),
              ),
            ),
          for (final promotion in offers.dishPromotions.where((promotion) => promotion.kind != DiscountKind.setPrice))
            Padding(
              key: Key('promotion-${promotion.id}'),
              padding: const EdgeInsets.only(bottom: AmansiSpacing.s),
              child: AmansiOfferStrip(
                title: promotion.name,
                detail: describeDishPromotion(l10n, promotion, localeName),
              ),
            ),
          if (offers.coupons.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.only(top: AmansiSpacing.xs, bottom: AmansiSpacing.s),
              child: Text(
                l10n.restaurantCouponsTitle,
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              ),
            ),
            for (final coupon in offers.coupons)
              CouponCodeTile(
                coupon: coupon,
                onUse: () {
                  ref.read(couponChoiceProvider.notifier).state = coupon.code;
                  showAmansiMessage(context, l10n.couponAppliedMessage(coupon.code), tone: AmansiMessageTone.success);
                },
              ),
          ],
        ],
      ),
    );
  }
}
