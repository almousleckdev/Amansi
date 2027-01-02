package com.amansi.regulars.interfaces;

import com.amansi.loyalty.domain.GuestLoyalty;
import org.jspecify.annotations.Nullable;

public record GuestCardResponse(int visits, int visitsNeeded) {

    static @Nullable GuestCardResponse from(@Nullable GuestLoyalty loyalty) {
        return loyalty == null || loyalty.visitsNeeded() == 0
            ? null : new GuestCardResponse(loyalty.visits(), loyalty.visitsNeeded());
    }
}
