package com.amansi.promotions.domain;

import org.jspecify.annotations.Nullable;

import java.util.UUID;

public record GiftCandidate(
    GiftReason reason, GiftTerms terms, OfferWindow window, @Nullable UUID campaignId, @Nullable String campaignTitle,
    @Nullable Long campaignBudget) {
}
