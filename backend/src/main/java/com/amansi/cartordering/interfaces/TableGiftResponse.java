package com.amansi.cartordering.interfaces;

import com.amansi.cartordering.application.GiftAtTable;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.UUID;

public record TableGiftResponse(UUID id, UUID personId, @Nullable String customerName, String dishName, Instant expiresAt) {

    static TableGiftResponse from(GiftAtTable offered) {
        return new TableGiftResponse(
            offered.gift().id(), offered.personId(), offered.customerName(), offered.gift().dishName(),
            offered.gift().expiresAt());
    }
}
