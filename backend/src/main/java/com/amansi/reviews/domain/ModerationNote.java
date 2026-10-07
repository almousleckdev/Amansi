package com.amansi.reviews.domain;

import org.jspecify.annotations.Nullable;

public final class ModerationNote {

    public static final int MAX_LENGTH = 500;

    private ModerationNote() {
    }

    public static String required(@Nullable String text) {
        var trimmed = text == null ? "" : text.trim();
        if (trimmed.isEmpty() || trimmed.length() > MAX_LENGTH) {
            throw new IllegalArgumentException("a reason of 1 to " + MAX_LENGTH + " characters is required");
        }
        return trimmed;
    }

    public static @Nullable String optional(@Nullable String text) {
        if (text == null || text.isBlank()) {
            return null;
        }
        return required(text);
    }
}
