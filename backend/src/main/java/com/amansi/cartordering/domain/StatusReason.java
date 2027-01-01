package com.amansi.cartordering.domain;

public final class StatusReason {

    private static final int MAX_LENGTH = 200;

    private StatusReason() {
    }

    public static String normalized(String reason) {
        var trimmed = reason.trim();
        if (trimmed.isEmpty() || trimmed.length() > MAX_LENGTH) {
            throw new IllegalArgumentException("the reason must be 1 to " + MAX_LENGTH + " characters");
        }
        return trimmed;
    }
}
