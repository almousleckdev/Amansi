package com.amansi.promotions.application;

import org.jspecify.annotations.Nullable;

import java.util.List;

public record PromotionPreview(@Nullable DishExample example, List<String> recentlyRaisedDishes) {
}
