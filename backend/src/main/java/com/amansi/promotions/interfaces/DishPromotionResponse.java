package com.amansi.promotions.interfaces;

import com.amansi.promotions.application.DishPromotion;
import com.amansi.promotions.domain.DiscountKind;
import com.amansi.promotions.domain.PromotionAudience;
import com.amansi.promotions.domain.PromotionOccasion;
import com.amansi.promotions.domain.SelectionKind;
import org.jspecify.annotations.Nullable;

import java.time.DayOfWeek;
import java.time.Instant;
import java.time.LocalTime;
import java.util.List;
import java.util.Set;
import java.util.UUID;

public record DishPromotionResponse(
    UUID id,
    String name,
    @Nullable String description,
    PromotionOccasion occasion,
    DiscountKind kind,
    long value,
    @Nullable Long minimumOrder,
    boolean newCustomersOnly,
    Instant validUntil,
    SelectionKind selection,
    List<UUID> itemIds,
    @Nullable Set<DayOfWeek> activeDays,
    @Nullable LocalTime activeFrom,
    @Nullable LocalTime activeUntil,
    boolean runsNow) {

    static DishPromotionResponse from(DishPromotion dishPromotion) {
        var promotion = dishPromotion.promotion();
        var details = promotion.details();
        var hours = details.hours();
        return new DishPromotionResponse(
            promotion.id(), details.name(), details.description(), details.occasion(), details.terms().kind(), details.terms().value(),
            details.terms().minimumOrder(), details.audience() == PromotionAudience.NEW_CUSTOMERS, details.window().until(),
            details.selection().kind(), details.selection().itemIds(), hours == null ? null : hours.days(),
            hours == null ? null : hours.from(), hours == null ? null : hours.until(), dishPromotion.runsNow());
    }
}
