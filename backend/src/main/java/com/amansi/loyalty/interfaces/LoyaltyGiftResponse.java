package com.amansi.loyalty.interfaces;

import com.amansi.loyalty.domain.LoyaltyGift;

import java.time.Instant;
import java.util.UUID;

public record LoyaltyGiftResponse(
    UUID id, UUID businessId, UUID locationId, String businessName, UUID productId, String dishName, Instant expiresAt) {

    static LoyaltyGiftResponse from(LoyaltyGift gift) {
        return new LoyaltyGiftResponse(
            gift.id(), gift.businessId(), gift.locationId(), gift.businessName(), gift.dish().productId(),
            gift.dish().name(), gift.expiresAt());
    }
}
