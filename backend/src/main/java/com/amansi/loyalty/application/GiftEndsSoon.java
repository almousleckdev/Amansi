package com.amansi.loyalty.application;

import com.amansi.loyalty.domain.LoyaltyGift;
import org.springframework.modulith.NamedInterface;

import java.time.Instant;
import java.util.UUID;

@NamedInterface
public record GiftEndsSoon(
    UUID customerId, UUID giftId, UUID locationId, String businessName, String dishName, Instant expiresAt) {

    static GiftEndsSoon of(LoyaltyGift gift) {
        return new GiftEndsSoon(
            gift.customerId(), gift.id(), gift.locationId(), gift.businessName(), gift.dish().name(), gift.expiresAt());
    }
}
