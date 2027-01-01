package com.amansi.promotions.interfaces;

import com.amansi.promotions.domain.DiscountKind;
import com.amansi.promotions.domain.DiscountTarget;
import com.amansi.promotions.domain.Promotion;
import com.amansi.promotions.domain.PromotionAudience;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.UUID;

public record ActivePromotionResponse(
    UUID id,
    String name,
    @Nullable String description,
    DiscountTarget target,
    DiscountKind kind,
    long value,
    @Nullable Long maxDiscount,
    @Nullable Long minimumOrder,
    boolean newCustomersOnly,
    Instant validUntil) {

    static ActivePromotionResponse from(Promotion promotion) {
        var terms = promotion.terms();
        return new ActivePromotionResponse(
            promotion.id(), promotion.name(), promotion.details().description(), terms.target(), terms.kind(), terms.value(),
            terms.maxDiscount(), terms.minimumOrder(), promotion.audience() == PromotionAudience.NEW_CUSTOMERS,
            promotion.details().window().until());
    }
}
