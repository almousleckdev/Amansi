import 'package:flutter/services.dart';

import '../drafts/coupon_draft.dart';

final couponCodeFormatters = <TextInputFormatter>[
  FilteringTextInputFormatter.allow(RegExp('[A-Za-z0-9]')),
  LengthLimitingTextInputFormatter(CouponDraft.longestCode),
  TextInputFormatter.withFunction((_, typed) => typed.copyWith(text: typed.text.toUpperCase())),
];
