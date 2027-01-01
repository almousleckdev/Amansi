import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../data/customer_coupon_dto.dart';
import '../coupon_words.dart';

class CustomerCouponCard extends ConsumerWidget {
  const CustomerCouponCard({super.key, required this.coupon, this.usable = true, this.selected = false, this.onTap});

  final CustomerCouponDto coupon;
  final bool usable;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final localeName = Localizations.localeOf(context).languageCode;
    final now = ref.watch(clockProvider)();
    return AmansiCouponCard(
      value: couponValue(l10n, coupon, localeName),
      unit: couponUnit(coupon),
      title: couponTitle(l10n, coupon),
      detail: couponConditions(l10n, coupon, localeName),
      footer: couponEnd(l10n, coupon, now, localeName),
      tag: couponEndsSoon(coupon, now) ? l10n.couponEndsSoon : null,
      muted: !usable || !coupon.isAvailable,
      selected: selected,
      onTap: onTap,
    );
  }
}
