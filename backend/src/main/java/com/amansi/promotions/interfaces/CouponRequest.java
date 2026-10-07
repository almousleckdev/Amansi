package com.amansi.promotions.interfaces;

import com.amansi.promotions.domain.Coupon;
import com.amansi.promotions.domain.CouponDetails;
import com.amansi.promotions.domain.DiscountKind;
import com.amansi.promotions.domain.DiscountTarget;
import com.amansi.promotions.domain.DiscountTerms;
import com.amansi.promotions.domain.Funding;
import com.amansi.promotions.domain.FundingParty;
import com.amansi.promotions.domain.OfferWindow;
import com.amansi.promotions.domain.PromotionOwner;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Positive;
import jakarta.validation.constraints.Size;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.UUID;

public record CouponRequest(
    @NotBlank @Size(max = 20) String code,
    @Nullable UUID campaignId,
    @Nullable @Size(max = 500) String description,
    @NotNull DiscountTarget target,
    @NotNull DiscountKind kind,
    @Positive long value,
    @Nullable @Positive Long maxDiscount,
    @Nullable @Positive Long minimumOrder,
    @Nullable FundingParty funding,
    @Nullable Integer platformShareBasisPoints,
    @Nullable @Positive Integer usageLimitTotal,
    @Nullable @Positive Integer usageLimitPerCustomer,
    @Nullable Boolean listed,
    @NotNull Instant validFrom,
    @NotNull Instant validUntil) {

    public CouponDetails toDetails(PromotionOwner owner) {
        var vendor = owner == PromotionOwner.VENDOR;
        return new CouponDetails(
            Coupon.normalise(code), campaignId, description, new DiscountTerms(target, kind, value, maxDiscount, minimumOrder),
            vendor ? Funding.vendor() : new Funding(funding != null ? funding : FundingParty.PLATFORM, platformShareBasisPoints),
            new OfferWindow(validFrom, validUntil), usageLimitTotal, usageLimitPerCustomer, listed == null || listed);
    }
}
