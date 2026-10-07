package com.amansi.promotions.interfaces;

import com.amansi.promotions.domain.Coupon;
import com.amansi.promotions.domain.DiscountKind;
import com.amansi.promotions.domain.DiscountTarget;
import com.amansi.promotions.domain.PromotionOwner;
import org.jspecify.annotations.Nullable;

import java.time.Instant;

public record CouponOfferResponse(
    String code,
    @Nullable String description,
    DiscountTarget target,
    DiscountKind kind,
    long value,
    @Nullable Long maxDiscount,
    @Nullable Long minimumOrder,
    boolean restaurantOnly,
    Instant validUntil) {

    static CouponOfferResponse from(Coupon coupon) {
        var terms = coupon.terms();
        return new CouponOfferResponse(
            coupon.code(), coupon.details().description(), terms.target(), terms.kind(), terms.value(), terms.maxDiscount(),
            terms.minimumOrder(), coupon.owner() == PromotionOwner.VENDOR, coupon.window().until());
    }
}
