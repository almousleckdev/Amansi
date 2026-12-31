package com.amansi.promotions.domain;

import org.jspecify.annotations.Nullable;

import java.util.List;
import java.util.UUID;

public record PromotionDetails(
    @Nullable UUID campaignId,
    String name,
    @Nullable String description,
    PromotionScope scope,
    List<UUID> locationIds,
    PromotionAudience audience,
    DiscountTerms terms,
    Funding funding,
    @Nullable Integer perCustomerLimit,
    @Nullable Integer totalUsageLimit,
    @Nullable Long totalBudget,
    OfferWindow window,
    int priority) {

    public PromotionDetails {
        if (name.isBlank() || name.trim().length() > 120) {
            throw new IllegalArgumentException("the name must be 1 to 120 characters");
        }
        if (description != null && description.length() > 500) {
            throw new IllegalArgumentException("the description must be at most 500 characters");
        }
        if (perCustomerLimit != null && perCustomerLimit <= 0 || totalUsageLimit != null && totalUsageLimit <= 0
                || totalBudget != null && totalBudget <= 0) {
            throw new IllegalArgumentException("a limit must be positive");
        }
        locationIds = locationIds.stream().sorted().toList();
    }
}
