import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../promotions/data/coupon_offer_dto.dart';
import '../../../promotions/presentation/promotion_label.dart';
import 'explore_banner_button.dart';

class ExploreCouponBanner extends StatelessWidget {
  const ExploreCouponBanner({super.key, required this.coupon, required this.onAction});

  final CouponOfferDto coupon;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final localeName = Localizations.localeOf(context).languageCode;
    return Container(
      key: const Key('coupon-banner'),
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: AmansiSpacing.m, vertical: AmansiSpacing.m),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AmansiColors.primary, AmansiColors.primarySoft],
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                  decoration: BoxDecoration(
                    color: AmansiColors.surface.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: Text(
                    l10n.exploreCouponTag,
                    style: const TextStyle(
                      color: AmansiColors.surface,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.6,
                    ),
                  ),
                ),
                const SizedBox(height: AmansiSpacing.s),
                Text(
                  l10n.exploreCouponTitle(coupon.code),
                  style: const TextStyle(color: AmansiColors.surface, fontSize: 18, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 2),
                Text(
                  describeCoupon(l10n, coupon, localeName),
                  style: TextStyle(color: AmansiColors.surface.withValues(alpha: 0.9), fontSize: 13),
                ),
              ],
            ),
          ),
          const SizedBox(width: AmansiSpacing.m),
          ExploreBannerButton(label: l10n.couponUseAction, onTap: onAction),
        ],
      ),
    );
  }
}
