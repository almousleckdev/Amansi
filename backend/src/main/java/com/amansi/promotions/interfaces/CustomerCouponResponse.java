package com.amansi.promotions.interfaces;

import com.amansi.promotions.application.CustomerCoupon;
import com.amansi.promotions.application.PersonalCouponState;
import com.amansi.promotions.domain.DiscountKind;
import com.amansi.promotions.domain.GiftReason;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.UUID;

public record CustomerCouponResponse(
    UUID id,
    String code,
    DiscountKind kind,
    long value,
    @Nullable Long maxDiscount,
    @Nullable Long minimumOrder,
    Instant validUntil,
    PersonalCouponState state,
    @Nullable GiftReason giftReason,
    @Nullable String campaignTitle) {

    static CustomerCouponResponse from(CustomerCoupon held) {
        var coupon = held.coupon();
        var gift = held.gift();
        return new CustomerCouponResponse(
            coupon.couponId(), coupon.code(), coupon.kind(), coupon.value(), coupon.maxDiscountMinorUnits(),
            coupon.minimumOrderMinorUnits(), coupon.validUntil(), coupon.state(), gift == null ? null : gift.reason(),
            gift == null ? null : gift.campaignTitle());
    }
}
