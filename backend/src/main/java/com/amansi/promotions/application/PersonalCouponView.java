package com.amansi.promotions.application;

import com.amansi.promotions.domain.CouponView;
import com.amansi.promotions.domain.DiscountKind;
import org.jspecify.annotations.Nullable;
import org.springframework.modulith.NamedInterface;

import java.time.Instant;
import java.util.UUID;

@NamedInterface
public record PersonalCouponView(
    UUID couponId,
    String code,
    DiscountKind kind,
    long value,
    @Nullable Long maxDiscountMinorUnits,
    @Nullable Long minimumOrderMinorUnits,
    Instant validUntil,
    PersonalCouponState state) {

    static PersonalCouponView of(CouponView view, Instant now) {
        var coupon = view.coupon();
        var terms = coupon.terms();
        var state = view.uses() > 0
            ? PersonalCouponState.USED
            : coupon.window().contains(now) ? PersonalCouponState.AVAILABLE : PersonalCouponState.EXPIRED;
        return new PersonalCouponView(
            coupon.id(), coupon.code(), terms.kind(), terms.value(), terms.maxDiscount(), terms.minimumOrder(),
            coupon.window().until(), state);
    }
}
