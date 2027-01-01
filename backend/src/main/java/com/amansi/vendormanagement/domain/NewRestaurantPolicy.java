package com.amansi.vendormanagement.domain;

import org.jspecify.annotations.Nullable;

import java.time.Duration;
import java.time.Instant;

public final class NewRestaurantPolicy {

    private static final Duration NEW_FOR = Duration.ofDays(30);

    private NewRestaurantPolicy() {
    }

    public static Instant approvedAfter(Instant now) {
        return now.minus(NEW_FOR);
    }

    public static @Nullable Instant newSince(@Nullable Instant approvedAt, Instant now) {
        return approvedAt != null && approvedAt.isAfter(approvedAfter(now)) ? approvedAt : null;
    }
}
