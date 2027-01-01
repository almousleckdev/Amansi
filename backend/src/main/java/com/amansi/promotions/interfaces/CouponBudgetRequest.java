package com.amansi.promotions.interfaces;

import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.PositiveOrZero;

public record CouponBudgetRequest(@NotNull @PositiveOrZero @Max(MOST) Long monthlyBudget) {

    static final long MOST = 1_000_000_000L;
}
