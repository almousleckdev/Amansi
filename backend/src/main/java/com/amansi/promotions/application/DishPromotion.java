package com.amansi.promotions.application;

import com.amansi.promotions.domain.Promotion;

public record DishPromotion(Promotion promotion, boolean runsNow) {
}
