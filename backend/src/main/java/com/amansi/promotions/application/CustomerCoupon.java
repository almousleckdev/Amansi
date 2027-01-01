package com.amansi.promotions.application;

import com.amansi.promotions.domain.GiftOrigin;
import org.jspecify.annotations.Nullable;

public record CustomerCoupon(PersonalCouponView coupon, @Nullable GiftOrigin gift) {
}
