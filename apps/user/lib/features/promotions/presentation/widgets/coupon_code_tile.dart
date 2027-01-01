import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../data/coupon_offer_dto.dart';
import '../promotion_label.dart';

class CouponCodeTile extends StatelessWidget {
  const CouponCodeTile({super.key, required this.coupon, required this.onUse});

  final CouponOfferDto coupon;
  final VoidCallback onUse;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final localeName = Localizations.localeOf(context).languageCode;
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
            onTap: onUse,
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
