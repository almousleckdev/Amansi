import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../data/customer_coupon_dto.dart';
import '../coupon_words.dart';
import '../promotion_label.dart';

class ReceivedCoupon extends ConsumerWidget {
  const ReceivedCoupon({super.key, required this.coupon, required this.onChooseMeal});

  static const _maxAmountWidth = 96.0;

  final CustomerCouponDto coupon;
  final VoidCallback onChooseMeal;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final localeName = Localizations.localeOf(context).languageCode;
    final now = ref.watch(clockProvider)();
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          l10n.couponReceivedTitle(couponTitle(l10n, coupon)),
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: AmansiSpacing.m),
        Container(
          padding: const EdgeInsets.all(AmansiSpacing.m),
          decoration: BoxDecoration(color: AmansiColors.primary, borderRadius: BorderRadius.circular(16)),
          child: Row(
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: _maxAmountWidth),
                child: AmansiCouponAmount(value: couponValue(l10n, coupon, localeName), unit: couponUnit(coupon)),
              ),
              const SizedBox(width: AmansiSpacing.m),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (coupon.minimumOrder case final minimum?)
                      Text(
                        describeMinimumOrder(l10n, minimum, localeName),
                        style: const TextStyle(color: AmansiColors.surface, fontSize: 15, fontWeight: FontWeight.w600),
                      ),
                    Text(
                      couponEnd(l10n, coupon, now, localeName),
                      style: const TextStyle(color: AmansiColors.surface, fontSize: 13),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AmansiSpacing.m),
        Text(
          l10n.couponReceivedMessage,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 13.5, color: AmansiColors.textMuted),
        ),
        const SizedBox(height: AmansiSpacing.m),
        AmansiButton(label: l10n.couponChooseMeal, onPressed: onChooseMeal),
      ],
    );
  }
}
