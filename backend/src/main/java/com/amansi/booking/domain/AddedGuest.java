package com.amansi.booking.domain;

import org.jspecify.annotations.Nullable;

import java.time.Duration;
import java.util.UUID;

public record AddedGuest(@Nullable String name, UUID addedBy, UUID requestId) {

    public static final int MAX_NAME_LENGTH = 80;
    public static final Duration DETAILS_KEPT_FOR = Duration.ofDays(30);

    public static AddedGuest named(String name, UUID addedBy, UUID requestId) {
        var trimmed = name.trim();
        if (trimmed.isEmpty() || trimmed.length() > MAX_NAME_LENGTH) {
            throw new IllegalArgumentException("the name must be 1 to " + MAX_NAME_LENGTH + " characters");
        }
        return new AddedGuest(trimmed, addedBy, requestId);
    }
}
