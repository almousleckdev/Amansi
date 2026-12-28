import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../checkout/presentation/providers/checkout_providers.dart';
import '../../data/coupon_offer_dto.dart';
import '../promotion_label.dart';
import '../providers/active_promotions_provider.dart';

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
            Container(
              key: Key('promotion-${promotion.id}'),
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: AmansiSpacing.s),
              padding: const EdgeInsets.all(AmansiSpacing.s + AmansiSpacing.xs),
              decoration: BoxDecoration(
                color: AmansiColors.primary.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const AmansiIcon(AmansiIcons.gift, color: AmansiColors.primary, size: 22),
                  const SizedBox(width: AmansiSpacing.s),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          describePromotion(l10n, promotion, localeName),
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AmansiColors.primary,
                          ),
                        ),
                        if (describePromotionCondition(l10n, promotion, localeName) case final condition?)
                          Text(condition, style: const TextStyle(fontSize: 12, color: AmansiColors.textMuted)),
                      ],
                    ),
                  ),
                ],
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
            for (final coupon in offers.coupons) _CouponTile(coupon: coupon, localeName: localeName),
          ],
        ],
      ),
    );
  }
}

class _CouponTile extends ConsumerWidget {
  const _CouponTile({required this.coupon, required this.localeName});

  final CouponOfferDto coupon;
  final String localeName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final condition = describeCouponCondition(l10n, coupon, localeName);
    return Container(
      key: Key('coupon-${coupon.code}'),
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: AmansiSpacing.s),
      padding: const EdgeInsets.all(AmansiSpacing.s + AmansiSpacing.xs),
      decoration: BoxDecoration(
        color: AmansiColors.danger.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AmansiColors.danger.withValues(alpha: 0.25)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  coupon.code,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AmansiColors.danger,
                    letterSpacing: 0.5,
                  ),
                ),
                Text(
                  describeCoupon(l10n, coupon, localeName),
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
                if (condition != null)
                  Text(condition, style: const TextStyle(fontSize: 12, color: AmansiColors.textMuted)),
                if (coupon.description case final description?)
                  Text(description, style: const TextStyle(fontSize: 12, color: AmansiColors.textMuted)),
              ],
            ),
          ),
          const SizedBox(width: AmansiSpacing.s),
          AmansiTappable(
            onTap: () {
              ref.read(checkoutCouponProvider.notifier).state = coupon.code;
              showAmansiMessage(context, l10n.couponAppliedMessage(coupon.code), tone: AmansiMessageTone.success);
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: AmansiSpacing.m, vertical: 8),
              decoration: BoxDecoration(color: AmansiColors.danger, borderRadius: BorderRadius.circular(16)),
              child: Text(
                l10n.couponUseAction,
                style: const TextStyle(color: AmansiColors.surface, fontWeight: FontWeight.w600, fontSize: 13),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
