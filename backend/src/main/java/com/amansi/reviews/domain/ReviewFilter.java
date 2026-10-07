package com.amansi.reviews.domain;

import org.jspecify.annotations.Nullable;

import java.time.Duration;
import java.time.Instant;
import java.util.Locale;

public enum ReviewFilter {
    ALL(Rating.MIN, Rating.MAX, null),
    RECENT(Rating.MIN, Rating.MAX, Duration.ofDays(30)),
    POSITIVE(Rating.POSITIVE_FROM, Rating.MAX, null),
    NEGATIVE(Rating.MIN, Rating.NEGATIVE_UP_TO, null);

    private final int minRating;
    private final int maxRating;
    private final @Nullable Duration window;

    ReviewFilter(int minRating, int maxRating, @Nullable Duration window) {
        this.minRating = minRating;
        this.maxRating = maxRating;
        this.window = window;
    }

    public int minRating() {
        return minRating;
    }

    public int maxRating() {
        return maxRating;
    }

    public @Nullable Instant since(Instant now) {
        return window == null ? null : now.minus(window);
    }

    public static ReviewFilter parse(@Nullable String value) {
        if (value == null || value.isBlank()) {
            return ALL;
        }
        return valueOf(value.trim().toUpperCase(Locale.ROOT));
    }
}
