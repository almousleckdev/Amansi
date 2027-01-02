import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../providers/checkout_providers.dart';
import '../rejected_code_label.dart';
import '../screens/checkout_coupon_screen.dart';

class CheckoutCouponRow extends ConsumerWidget {
  const CheckoutCouponRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final code = ref.watch(usedCouponProvider);
    final quote = ref.watch(checkoutQuoteProvider).valueOrNull;
    final rejection = quote?.rejectedCodes.where((rejected) => rejected.code == code).firstOrNull;
    final hasAutomaticDiscount =
        quote?.discounts.any((discount) => !discount.isCoupon && !discount.isLoyaltyGift) ?? false;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AmansiSpacing.m, vertical: AmansiSpacing.s),
      decoration: BoxDecoration(
        color: AmansiColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AmansiColors.shimmerBase),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AmansiTappable(
            onTap: () =>
                Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const CheckoutCouponScreen())),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AmansiSpacing.s),
              child: Row(
                children: [
                  Text(l10n.checkoutCouponLabel, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                  const SizedBox(width: AmansiSpacing.m),
                  Expanded(
                    child: Text(
                      code.isEmpty ? l10n.checkoutCouponEmpty : code,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.end,
                      style: TextStyle(
                        color: code.isEmpty ? AmansiColors.textMuted : AmansiColors.textPrimary,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  const SizedBox(width: AmansiSpacing.xs),
                  const AmansiIcon(AmansiIcons.chevronRight, color: AmansiColors.textMuted, size: 20),
                ],
              ),
            ),
          ),
          if (rejection != null)
            Padding(
              padding: const EdgeInsets.only(bottom: AmansiSpacing.s),
              child: Text(
                l10n.couponRejectedLine(rejection.code, describeRejectedCode(l10n, rejection.reason)) +
                    (hasAutomaticDiscount ? ' ${l10n.couponStillPromotion}' : ''),
                style: const TextStyle(color: AmansiColors.danger, fontSize: 13),
              ),
            ),
        ],
      ),
    );
  }
}
