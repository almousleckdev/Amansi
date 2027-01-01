package com.amansi.promotions.domain;

import org.jspecify.annotations.Nullable;

public record PromotionResults(long uses, long amountGiven, @Nullable Long sales, @Nullable Long newCustomers) {

    public static final PromotionResults NONE = new PromotionResults(0, 0, 0L, 0L);
}
