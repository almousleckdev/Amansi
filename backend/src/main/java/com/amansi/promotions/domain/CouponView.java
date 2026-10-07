package com.amansi.promotions.domain;

import org.jspecify.annotations.Nullable;

public record CouponView(Coupon coupon, @Nullable String businessName, long uses, long amountGiven) {
}
