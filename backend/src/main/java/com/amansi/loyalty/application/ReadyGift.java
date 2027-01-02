package com.amansi.loyalty.application;

import com.amansi.loyalty.domain.LoyaltyGift;
import org.springframework.modulith.NamedInterface;

import java.time.Instant;
import java.util.UUID;

@NamedInterface
public record ReadyGift(UUID id, UUID customerId, UUID productId, String dishName, Instant expiresAt) {

    static ReadyGift of(LoyaltyGift gift) {
        return new ReadyGift(
            gift.id(), gift.customerId(), gift.dish().productId(), gift.dish().name(), gift.expiresAt());
    }
}
