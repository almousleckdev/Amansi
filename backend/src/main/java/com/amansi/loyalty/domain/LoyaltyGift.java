package com.amansi.loyalty.domain;

import org.springframework.modulith.NamedInterface;

import java.time.Instant;
import java.util.UUID;

@NamedInterface
public record LoyaltyGift(
    UUID id, UUID cardId, UUID businessId, UUID customerId, UUID locationId, String businessName, GiftDish dish,
    Instant expiresAt) {

    public static LoyaltyGift wonWith(LoyaltyCard card, CountedVisit visit) {
        return new LoyaltyGift(
            UUID.randomUUID(), card.id(), card.businessId(), card.customerId(), visit.locationId(), visit.businessName(),
            card.dish(), visit.finishedAt().plus(LoyaltyRule.GIFT_LASTS));
    }
}
