package com.amansi.calls.domain;

import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.Optional;

public record RoomPresence(@Nullable Instant customerSince, @Nullable Instant riderSince) {

    public static RoomPresence nobody() {
        return new RoomPresence(null, null);
    }

    public boolean both() {
        return customerSince != null && riderSince != null;
    }

    public Optional<Instant> bothSince() {
        if (customerSince == null || riderSince == null) {
            return Optional.empty();
        }
        return Optional.of(customerSince.isAfter(riderSince) ? customerSince : riderSince);
    }
}
