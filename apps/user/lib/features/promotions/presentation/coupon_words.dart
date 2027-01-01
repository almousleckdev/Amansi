import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/material.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../data/coupon_gift_reason.dart';
import '../data/customer_coupon_dto.dart';
import '../data/personal_coupon_state.dart';
import 'promotion_label.dart';

const _endingSoon = Duration(days: 2);

MoneyDto _money(int amount) => MoneyDto(amountMinorUnits: amount, currency: 'XOF');

String couponValue(AppLocalizations l10n, CustomerCouponDto coupon, String localeName) => coupon.isPercentage
    ? l10n.offerChipPercentOff(percentLabel(coupon.value, localeName))
    : _money(coupon.value).formatAmount(localeName);

String? couponUnit(CustomerCouponDto coupon) => coupon.isPercentage ? null : _money(coupon.value).symbol;

String couponTitle(AppLocalizations l10n, CustomerCouponDto coupon) => switch (coupon.giftReason) {
  CouponGiftReason.welcome => l10n.rewardAsInvitee,
  CouponGiftReason.comeBack => l10n.couponWelcomeBack,
  CouponGiftReason.campaign => coupon.campaignTitle ?? l10n.couponFromNaddina,
  null => l10n.couponFromReferral,
};

String couponConditions(AppLocalizations l10n, CustomerCouponDto coupon, String localeName) => [
  if (coupon.minimumOrder case final minimum?) describeMinimumOrder(l10n, minimum, localeName),
  if (coupon.maxDiscount case final most?) l10n.rewardUpTo(_money(most).format(localeName)),
  l10n.couponAllRestaurants,
].join(', ');

String couponEnd(AppLocalizations l10n, CustomerCouponDto coupon, DateTime now, String localeName) {
  final date = lastDayLabel(coupon.validUntil, localeName);
  if (coupon.state == PersonalCouponState.used) return l10n.couponUsed;
  if (coupon.state == PersonalCouponState.expired) return l10n.couponEndedOn(date);
  final end = operatingTime(coupon.validUntil);
  final days = DateUtils.dateOnly(end).difference(DateUtils.dateOnly(operatingTime(now))).inDays;
  return days <= 0 ? l10n.couponEndsToday(formatOperatingTime(end)) : l10n.couponDaysLeft(days);
}

bool couponEndsSoon(CustomerCouponDto coupon, DateTime now) =>
    coupon.isAvailable && coupon.validUntil.difference(now) <= _endingSoon;
