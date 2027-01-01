import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/widgets.dart';

import '../../data/coupon.dart';
import '../../data/coupon_details.dart';
import 'discount_draft.dart';
import 'offer_draft.dart';

class CouponDraft extends DiscountDraft {
  CouponDraft({required super.now, Coupon? coupon})
    : _listed = coupon?.details.listed ?? true,
      super(details: coupon?.details, usualKind: DiscountKind.fixed, usualCustomerLimit: 1) {
    code = addField(coupon?.details.code);
    markSaved();
  }

  static const shortestCode = 4;
  static const longestCode = 20;

  late final TextEditingController code;
  bool _listed;

  bool get listed => _listed;

  @override
  CouponDetails get details => CouponDetails(
    code: code.text.trim().toUpperCase(),
    listed: _listed,
    terms: terms,
    period: period,
    description: OfferDraft.textOf(description),
    campaignId: campaignId,
    customerLimit: OfferDraft.amountOf(customerLimit),
    totalLimit: OfferDraft.amountOf(totalLimit),
  );

  @override
  List<Object?> get content => [...super.content, _listed];

  @override
  bool get isComplete => super.isComplete && code.text.trim().length >= shortestCode;

  void chooseListed({required bool listed}) {
    _listed = listed;
    notifyListeners();
  }
}
