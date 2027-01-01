package com.amansi.promotions.interfaces;

import com.amansi.promotions.domain.GiftReason;
import com.amansi.promotions.domain.GiftRule;
import com.amansi.promotions.domain.GiftTerms;
import org.jspecify.annotations.Nullable;

public record GiftRuleResponse(GiftReason reason, boolean enabled, @Nullable GiftTerms coupon, @Nullable Integer validDays) {

    static GiftRuleResponse from(GiftRule rule) {
        return new GiftRuleResponse(rule.reason(), rule.enabled(), rule.terms(), rule.validDays());
    }
}
