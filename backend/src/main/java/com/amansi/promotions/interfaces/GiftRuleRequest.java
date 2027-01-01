package com.amansi.promotions.interfaces;

import com.amansi.promotions.domain.GiftReason;
import com.amansi.promotions.domain.GiftRule;
import jakarta.validation.Valid;
import jakarta.validation.constraints.NotNull;
import org.jspecify.annotations.Nullable;

public record GiftRuleRequest(@NotNull Boolean enabled, @Nullable @Valid GiftTermsRequest coupon, @Nullable Integer validDays) {

    GiftRule toRule(GiftReason reason) {
        return new GiftRule(reason, enabled, coupon == null ? null : coupon.toTerms(), validDays);
    }
}
