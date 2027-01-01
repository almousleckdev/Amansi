package com.amansi.promotions.domain;

import org.jspecify.annotations.Nullable;

public record OfferFilter(
    @Nullable OfferStatus status, @Nullable PromotionOwner owner, @Nullable FundingParty funding, @Nullable String search,
    boolean hidingRemoved) {
}
