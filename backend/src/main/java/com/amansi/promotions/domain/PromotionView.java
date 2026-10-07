package com.amansi.promotions.domain;

import org.jspecify.annotations.Nullable;

public record PromotionView(Promotion promotion, @Nullable String businessName, long uses, long amountGiven) {
}
