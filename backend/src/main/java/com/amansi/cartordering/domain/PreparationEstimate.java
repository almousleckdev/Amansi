package com.amansi.cartordering.domain;

import java.time.Duration;
import java.time.Instant;

import org.jspecify.annotations.Nullable;

public final class PreparationEstimate {

    private PreparationEstimate() {
    }

    public static @Nullable Instant readyAt(@Nullable Instant acceptedAt, @Nullable Integer preparationMinutes) {
        return acceptedAt == null || preparationMinutes == null
            ? null : acceptedAt.plus(Duration.ofMinutes(preparationMinutes));
    }
}
