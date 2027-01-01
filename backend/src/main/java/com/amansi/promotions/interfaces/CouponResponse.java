package com.amansi.promotions.interfaces;

import com.amansi.promotions.domain.Coupon;
import com.amansi.promotions.domain.CouponView;
import com.amansi.promotions.domain.DiscountKind;
import com.amansi.promotions.domain.DiscountTarget;
import com.amansi.promotions.domain.FundingParty;
import com.amansi.promotions.domain.OfferStatus;
import com.amansi.promotions.domain.PromotionOwner;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.UUID;

public record CouponResponse(
    UUID id,
    String code,
    PromotionOwner owner,
    @Nullable UUID businessId,
    @Nullable String businessName,
    @Nullable UUID campaignId,
    @Nullable String description,
    DiscountTarget target,
    DiscountKind kind,
    long value,
    @Nullable Long maxDiscount,
    @Nullable Long minimumOrder,
    FundingParty funding,
    @Nullable Integer platformShareBasisPoints,
    @Nullable Integer usageLimitTotal,
    @Nullable Integer usageLimitPerCustomer,
    boolean listed,
    Instant validFrom,
    Instant validUntil,
    OfferStatus status,
    @Nullable String rejectionReason,
    boolean pausedByPlatform,
    @Nullable String pauseReason,
    long uses,
    long amountGiven,
    Instant createdAt) {

    static CouponResponse from(CouponView view) {
        return of(view.coupon(), view.businessName(), view.uses(), view.amountGiven());
    }

    static CouponResponse from(Coupon coupon) {
        return of(coupon, null, 0, 0);
    }

    private static CouponResponse of(Coupon coupon, @Nullable String businessName, long uses, long amountGiven) {
        var details = coupon.details();
        return new CouponResponse(
            coupon.id(), coupon.code(), coupon.owner(), coupon.businessId(), businessName, details.campaignId(), details.description(),
            details.terms().target(), details.terms().kind(), details.terms().value(), details.terms().maxDiscount(),
            details.terms().minimumOrder(), details.funding().party(), details.funding().platformShareBasisPoints(),
            details.usageLimitTotal(), details.usageLimitPerCustomer(), details.listed(), details.window().from(), details.window().until(),
            coupon.status(), coupon.lifecycle().rejectionReason(), coupon.lifecycle().isPausedByPlatform(),
            coupon.lifecycle().pauseReason(), uses, amountGiven, coupon.createdAt());
    }
}
