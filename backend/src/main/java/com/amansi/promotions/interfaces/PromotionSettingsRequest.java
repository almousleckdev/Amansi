package com.amansi.promotions.interfaces;

import jakarta.validation.constraints.Positive;
import org.jspecify.annotations.Nullable;

public record PromotionSettingsRequest(@Nullable @Positive Long lowPriceLimit) {
}
