package com.amansi.promotions.domain;

import org.jspecify.annotations.Nullable;

public record CampaignFilter(
    @Nullable CampaignStatus status, @Nullable PromotionOwner owner, @Nullable String search, boolean hidingRemoved) {
}
